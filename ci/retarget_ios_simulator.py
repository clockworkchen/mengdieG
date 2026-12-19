#!/usr/bin/env python3
"""Rewrite legacy device arm64 vendor binaries so the iOS Simulator linker accepts them.

Old fat libraries in this repo ship an arm64 slice tagged as iOS device. Apple
Silicon simulators require an arm64 slice tagged as iOS Simulator. This script
copies those vendor binaries, retags the arm64 slice, and writes a search-path
tree that can be prepended ahead of the original device binaries.
"""

from __future__ import annotations

import argparse
import os
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

FAT_MAGIC = 0xCAFEBABE
FAT_MAGIC_64 = 0xCAFEBABF
MH_MAGIC_64 = 0xFEEDFACF
CPU_TYPE_ARM64 = 0x0100000C

LC_SEGMENT_64 = 0x19
LC_SYMTAB = 0x2
LC_DYSYMTAB = 0xB
LC_TWOLEVEL_HINTS = 0x16
LC_CODE_SIGNATURE = 0x1D
LC_SEGMENT_SPLIT_INFO = 0x1E
LC_DYLD_INFO = 0x22
LC_DYLD_INFO_ONLY = 0x80000022
LC_VERSION_MIN_IPHONEOS = 0x25
LC_FUNCTION_STARTS = 0x26
LC_DATA_IN_CODE = 0x29
LC_DYLIB_CODE_SIGN_DRS = 0x2B
LC_LINKER_OPTIMIZATION_HINT = 0x2E
LC_NOTE = 0x31
LC_BUILD_VERSION = 0x32
LC_DYLD_EXPORTS_TRIE = 0x80000033
LC_DYLD_CHAINED_FIXUPS = 0x80000034
LC_ATOM_INFO = 0x36
LC_FUNCTION_VARIANTS = 0x37
LC_FUNCTION_VARIANT_FIXUPS = 0x38
LC_ENCRYPTION_INFO_64 = 0x2C

PLATFORM_IOSSIMULATOR = 7

LINKEDIT_DATA_COMMANDS = {
    LC_CODE_SIGNATURE,
    LC_SEGMENT_SPLIT_INFO,
    LC_FUNCTION_STARTS,
    LC_DATA_IN_CODE,
    LC_DYLIB_CODE_SIGN_DRS,
    LC_LINKER_OPTIMIZATION_HINT,
    LC_DYLD_EXPORTS_TRIE,
    LC_DYLD_CHAINED_FIXUPS,
    LC_ATOM_INFO,
    LC_FUNCTION_VARIANTS,
    LC_FUNCTION_VARIANT_FIXUPS,
}


def u32(data: bytes | bytearray, off: int) -> int:
    return struct.unpack_from("<I", data, off)[0]


def bump_offset(buf: bytearray, abs_off: int, header_end: int, shift: int) -> None:
    value = u32(buf, abs_off)
    if value >= header_end and value != 0:
        struct.pack_into("<I", buf, abs_off, value + shift)


def first_payload_offset(data: bytes, commands: list[tuple[int, int, int]]) -> int | None:
    first: int | None = None

    def consider(value: int) -> None:
        nonlocal first
        if value and (first is None or value < first):
            first = value

    for cmd, _cmdsize, cmd_off in commands:
        if cmd == LC_SEGMENT_64:
            consider(struct.unpack_from("<Q", data, cmd_off + 40)[0])
            nsects = u32(data, cmd_off + 64)
            sect_off = cmd_off + 72
            for _sect in range(nsects):
                consider(u32(data, sect_off + 48))
                consider(u32(data, sect_off + 56))
                sect_off += 80
        elif cmd == LC_SYMTAB:
            consider(u32(data, cmd_off + 8))
            consider(u32(data, cmd_off + 16))
        elif cmd == LC_DYSYMTAB:
            for field in (32, 40, 48, 56, 64, 72):
                consider(u32(data, cmd_off + field))
        elif cmd in (LC_DYLD_INFO, LC_DYLD_INFO_ONLY):
            for field in (8, 16, 24, 32, 40):
                consider(u32(data, cmd_off + field))
        elif cmd in LINKEDIT_DATA_COMMANDS or cmd in {
            LC_TWOLEVEL_HINTS,
            LC_ENCRYPTION_INFO_64,
            LC_NOTE,
        }:
            consider(u32(data, cmd_off + 8))
    return first


def rewrite_macho64(data: bytes) -> bytes:
    if u32(data, 0) != MH_MAGIC_64:
        raise ValueError("expected 64-bit Mach-O")

    ncmds = u32(data, 16)
    sizeofcmds = u32(data, 20)
    header_end = 32 + sizeofcmds

    commands: list[tuple[int, int, int]] = []
    off = 32
    version_index = None
    has_build_version = False
    for index in range(ncmds):
        cmd = u32(data, off)
        cmdsize = u32(data, off + 4)
        if cmdsize < 8:
            raise ValueError("invalid load command size")
        commands.append((cmd, cmdsize, off))
        if cmd == LC_BUILD_VERSION:
            has_build_version = True
        if cmd == LC_VERSION_MIN_IPHONEOS:
            version_index = index
        off += cmdsize

    if has_build_version:
        out = bytearray(data)
        for cmd, _cmdsize, cmd_off in commands:
            if cmd == LC_BUILD_VERSION:
                struct.pack_into("<I", out, cmd_off + 8, PLATFORM_IOSSIMULATOR)
        return bytes(out)

    if version_index is None:
        raise ValueError("Mach-O object has neither LC_BUILD_VERSION nor LC_VERSION_MIN_IPHONEOS")

    shift = 8
    new_sizeofcmds = sizeofcmds + shift
    new_cmds = bytearray()
    for cmd, cmdsize, cmd_off in commands:
        blob = data[cmd_off : cmd_off + cmdsize]
        if cmd == LC_VERSION_MIN_IPHONEOS:
            version, sdk = struct.unpack_from("<II", blob, 8)
            new_cmds += struct.pack(
                "<IIIIII",
                LC_BUILD_VERSION,
                24,
                PLATFORM_IOSSIMULATOR,
                version,
                sdk,
                0,
            )
        else:
            new_cmds += blob

    payload_off = first_payload_offset(data, commands)
    if payload_off is not None and payload_off - header_end >= shift:
        out = bytearray(data)
        struct.pack_into("<I", out, 20, new_sizeofcmds)
        out[32 : 32 + new_sizeofcmds] = new_cmds
        return bytes(out)

    rest = data[header_end:]
    out = bytearray(32 + new_sizeofcmds + len(rest))
    out[0:32] = data[0:32]
    struct.pack_into("<I", out, 20, new_sizeofcmds)
    out[32 : 32 + new_sizeofcmds] = new_cmds
    out[32 + new_sizeofcmds :] = rest

    cmd_off = 32
    for _ in range(ncmds):
        cmd = u32(out, cmd_off)
        cmdsize = u32(out, cmd_off + 4)
        if cmd == LC_SEGMENT_64:
            bump_offset(out, cmd_off + 40, header_end, shift)
            nsects = u32(out, cmd_off + 64)
            sect_off = cmd_off + 72
            for _sect in range(nsects):
                bump_offset(out, sect_off + 48, header_end, shift)
                bump_offset(out, sect_off + 56, header_end, shift)
                sect_off += 80
        elif cmd == LC_SYMTAB:
            bump_offset(out, cmd_off + 8, header_end, shift)
            bump_offset(out, cmd_off + 16, header_end, shift)
        elif cmd == LC_DYSYMTAB:
            for field in (32, 40, 48, 56, 64, 72):
                bump_offset(out, cmd_off + field, header_end, shift)
        elif cmd in (LC_DYLD_INFO, LC_DYLD_INFO_ONLY):
            for field in (8, 16, 24, 32, 40):
                bump_offset(out, cmd_off + field, header_end, shift)
        elif cmd == LC_TWOLEVEL_HINTS:
            bump_offset(out, cmd_off + 8, header_end, shift)
        elif cmd == LC_ENCRYPTION_INFO_64:
            bump_offset(out, cmd_off + 8, header_end, shift)
        elif cmd == LC_NOTE:
            bump_offset(out, cmd_off + 8, header_end, shift)
        elif cmd in LINKEDIT_DATA_COMMANDS:
            bump_offset(out, cmd_off + 8, header_end, shift)
        cmd_off += cmdsize
    return bytes(out)


def is_macho64(data: bytes) -> bool:
    return len(data) >= 4 and u32(data, 0) == MH_MAGIC_64


def rewrite_archive(data: bytes) -> bytes:
    if not data.startswith(b"!<arch>\n"):
        raise ValueError("not an archive")

    members: list[tuple[bytes, bytes]] = []
    off = 8
    while off + 60 <= len(data):
        header = data[off : off + 60]
        if header == b"\0" * 60:
            break
        name = header[0:16]
        size = int(header[48:58].decode("ascii").strip() or "0")
        body_off = off + 60
        body = data[body_off : body_off + size]
        raw_name = name.decode("ascii", "replace").strip()
        if raw_name.startswith("#1/"):
            name_len = int(raw_name[3:])
            raw_name = body[:name_len].split(b"\0", 1)[0].decode("utf-8", "replace")
            payload = body[name_len:]
        else:
            raw_name = raw_name.rstrip("/")
            payload = body

        if raw_name in {"", "/", "//", "__.SYMDEF", "__.SYMDEF SORTED"} or raw_name.startswith("__.SYMDEF"):
            off = body_off + size + (size & 1)
            continue

        if is_macho64(payload):
            payload = rewrite_macho64(payload)
        members.append((raw_name.encode("utf-8"), payload))
        off = body_off + size + (size & 1)

    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
        objects = []
        for index, (name, payload) in enumerate(members):
            filename = f"{index:04d}_{Path(name.decode('utf-8', 'replace')).name or 'member.o'}"
            object_path = tmp_path / filename
            object_path.write_bytes(payload)
            objects.append(str(object_path))
        output = tmp_path / "out.a"
        subprocess.check_call(["libtool", "-static", "-o", str(output), *objects], stdout=subprocess.DEVNULL)
        return output.read_bytes()


def extract_arm64_slice(path: Path) -> bytes:
    data = path.read_bytes()
    magic_be = struct.unpack_from(">I", data, 0)[0]
    if magic_be in (FAT_MAGIC, FAT_MAGIC_64):
        with tempfile.TemporaryDirectory() as tmp:
            thin = Path(tmp) / "thin"
            subprocess.check_call(
                ["xcrun", "lipo", str(path), "-thin", "arm64", "-output", str(thin)],
                stdout=subprocess.DEVNULL,
            )
            return thin.read_bytes()
    return data


def wrap_fat_arm64(thin: bytes) -> bytes:
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / "thin"
        dst = Path(tmp) / "fat"
        src.write_bytes(thin)
        subprocess.check_call(
            ["xcrun", "lipo", "-create", str(src), "-output", str(dst)],
            stdout=subprocess.DEVNULL,
        )
        return dst.read_bytes()


def rewrite_binary(path: Path) -> bytes:
    data = extract_arm64_slice(path)
    if data.startswith(b"!<arch>\n"):
        return rewrite_archive(data)
    if is_macho64(data):
        rewritten = rewrite_macho64(data)
        if path.parent.name.endswith(".framework"):
            return wrap_fat_arm64(rewritten)
        return rewritten
    raise ValueError(f"unsupported binary format: {path}")


def iter_vendor_binaries(root: Path) -> list[Path]:
    binaries: list[Path] = []
    skip_dirs = {".git", "DerivedData", "build", "xcuserdata"}
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [name for name in dirnames if name not in skip_dirs]
        current = Path(dirpath)
        for dirname in list(dirnames):
            if dirname.endswith(".framework"):
                binary = current / dirname / dirname[: -len(".framework")]
                if binary.is_file() and not binary.is_symlink():
                    binaries.append(binary)
        for filename in filenames:
            candidate = current / filename
            if filename.endswith(".a") and candidate.is_file() and not candidate.is_symlink():
                binaries.append(candidate)
    return sorted(set(binaries))


def copy_framework(src_framework: Path, dst_framework: Path) -> None:
    if dst_framework.exists():
        shutil.rmtree(dst_framework)
    shutil.copytree(src_framework, dst_framework, symlinks=True)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", default=".", help="repository root")
    parser.add_argument("--out", required=True, help="output directory for simulator vendor tree")
    args = parser.parse_args()

    root = Path(args.root).resolve()
    out = Path(args.out).resolve()
    lib_dir = out / "lib"
    fw_dir = out / "Frameworks"
    if out.exists():
        shutil.rmtree(out)
    lib_dir.mkdir(parents=True)
    fw_dir.mkdir(parents=True)

    rewritten = 0
    for binary in iter_vendor_binaries(root):
        relative = binary.relative_to(root)
        try:
            payload = rewrite_binary(binary)
        except Exception as exc:  # noqa: BLE001 - surface the vendor path with the failure
            print(f"failed to retarget {relative}: {exc}", file=sys.stderr)
            return 1

        if binary.parent.name.endswith(".framework"):
            dst_framework = fw_dir / binary.parent.name
            copy_framework(binary.parent, dst_framework)
            (dst_framework / binary.name).write_bytes(payload)
        else:
            (lib_dir / binary.name).write_bytes(payload)
            if binary.suffix == ".a" and not binary.name.startswith("lib"):
                (lib_dir / f"lib{binary.stem}.a").write_bytes(payload)
        rewritten += 1
        print(f"retargeted {relative}")

    search_paths = out / "search-paths.txt"
    search_paths.write_text(f"{lib_dir}\n{fw_dir}\n", encoding="utf-8")
    print(f"rewrote {rewritten} vendor binaries into {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

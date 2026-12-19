#!/bin/bash
# Canonical iOS build and test entrypoint.
# Local Macs, Cursor cloud macOS, and GitHub Actions should all run this script.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

COMMAND="${1:-all}"
OUT="${OUT:-${RUNNER_TEMP:-$ROOT/build}/ios}"
DD_DEVICE="$OUT/dd-iphoneos"
DD_SIM="$OUT/dd-iphonesimulator"
SIM_VENDOR="$OUT/sim-vendor"
APP_NAME="1v1demo"
SCHEME="beijing"
WORKSPACE="beijing.xcworkspace"
CONFIGURATION="Debug"

mkdir -p "$OUT"

log() {
  printf '==> %s\n' "$*"
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "missing required command: $1" >&2
    exit 1
  }
}

is_lfs_pointer() {
  local path="$1"
  [[ -f "$path" ]] || return 1
  grep -q '^version https://git-lfs.github.com/spec/v1$' "$path"
}

prepare() {
  need_cmd xcodebuild
  need_cmd xcrun
  need_cmd python3
  log "Xcode $(xcodebuild -version | tr '\n' ' ')"

  if is_lfs_pointer "AgoraRtcKit.framework/AgoraRtcKit" || is_lfs_pointer "beijing/faceunity/libnama.a"; then
    need_cmd git
    log "Fetching Git LFS vendor binaries"
    GIT_LFS_SKIP_SMUDGE= git lfs pull
  fi

  if is_lfs_pointer "AgoraRtcKit.framework/AgoraRtcKit" || is_lfs_pointer "beijing/faceunity/libnama.a"; then
    echo "Git LFS vendor binaries are still pointers" >&2
    exit 1
  fi

  cmp -s Podfile.lock Pods/Manifest.lock || {
    echo "Podfile.lock and Pods/Manifest.lock differ" >&2
    exit 1
  }
}

json_test() {
  local src="beijing/Base/Tool/Json"
  local bin="$OUT/json-test"
  log "Running JSON parser test"
  xcrun --sdk macosx clang -fobjc-arc -framework Foundation \
    -I"$src" "$src/SBJsonBase.m" "$src/SBJsonParser.m" ci/json-test.m -o "$bin"
  "$bin"
}

verify_app() {
  local app="$1"
  local platform="$2"
  test -x "$app/$APP_NAME"
  xcrun lipo "$app/$APP_NAME" -verify_arch arm64
  local info
  info="$(xcrun vtool -show-build "$app/$APP_NAME" || true)"
  if [[ "$platform" == "iphoneos" ]]; then
    echo "$info" | grep -q 'platform IOS$' || echo "$info" | grep -q 'platform 2$' || true
  fi
  /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist" | grep -qx 'com.ailianmake2.chat'
}

build_device() {
  log "Building unsigned iOS device app"
  xcodebuild \
    -workspace "$WORKSPACE" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -destination 'generic/platform=iOS' \
    -derivedDataPath "$DD_DEVICE" \
    CODE_SIGNING_ALLOWED=NO \
    build
  local app="$DD_DEVICE/Build/Products/Debug-iphoneos/$APP_NAME.app"
  verify_app "$app" iphoneos
  ditto -c -k --keepParent "$app" "$OUT/$APP_NAME-iphoneos.zip"
  log "Device app: $app"
}

pick_simulator() {
  local booted
  booted="$(xcrun simctl list devices booted | awk -F '[()]' '/iPhone/ {print $2; exit}')"
  if [[ -n "$booted" ]]; then
    printf '%s\n' "$booted"
    return
  fi
  xcrun simctl list devices available | awk -F '[()]' '/iPhone/ {print $2; exit}'
}

prepare_sim_vendor() {
  log "Retargeting vendor binaries for iOS Simulator"
  python3 ci/retarget_ios_simulator.py --root "$ROOT" --out "$SIM_VENDOR"
}

build_simulator() {
  prepare_sim_vendor
  local udid
  udid="$(pick_simulator)"
  if [[ -z "$udid" ]]; then
    echo "no available iPhone simulator" >&2
    exit 1
  fi
  xcrun simctl boot "$udid" >/dev/null 2>&1 || true
  log "Building iOS Simulator app on $udid"
  xcodebuild \
    -workspace "$WORKSPACE" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -destination "platform=iOS Simulator,id=$udid" \
    -derivedDataPath "$DD_SIM" \
    CODE_SIGNING_ALLOWED=NO \
    LIBRARY_SEARCH_PATHS="$SIM_VENDOR/lib \$(inherited)" \
    FRAMEWORK_SEARCH_PATHS="$SIM_VENDOR/Frameworks \$(inherited)" \
    build
  local app="$DD_SIM/Build/Products/Debug-iphonesimulator/$APP_NAME.app"
  verify_app "$app" iphonesimulator
  finalize_simulator_app
  log "Simulator app: $app"
}

finalize_simulator_app() {
  local app="$DD_SIM/Build/Products/Debug-iphonesimulator/$APP_NAME.app"
  test -d "$app"
  # xcodebuild test rebuilds the app and can re-embed original device slices.
  if [[ -d "$app/Frameworks" ]]; then
    local fw
    for fw in "$app/Frameworks/"*.framework; do
      [[ -d "$fw" ]] || continue
      local name
      name="$(basename "$fw" .framework)"
      if [[ -f "$SIM_VENDOR/Frameworks/$name.framework/$name" ]]; then
        cp "$SIM_VENDOR/Frameworks/$name.framework/$name" "$fw/$name"
        codesign --force --sign - --timestamp=none "$fw" >/dev/null
      fi
    done
  fi
  codesign --force --sign - --timestamp=none "$app" >/dev/null
}

run_simulator() {
  local udid app
  udid="$(pick_simulator)"
  app="$DD_SIM/Build/Products/Debug-iphonesimulator/$APP_NAME.app"
  test -d "$app"
  log "Installing and launching simulator app"
  finalize_simulator_app
  xcrun simctl uninstall "$udid" com.ailianmake2.chat >/dev/null 2>&1 || true
  xcrun simctl install "$udid" "$app"
  xcrun simctl launch --terminate-running-process "$udid" com.ailianmake2.chat
  sleep 5
  if ! xcrun simctl spawn "$udid" launchctl list | grep 'UIKitApplication:com.ailianmake2.chat' >/dev/null; then
    echo "simulator app failed to stay running" >&2
    exit 1
  fi
}

unit_test() {
  local udid
  udid="$(pick_simulator)"
  if [[ ! -d "$SIM_VENDOR/lib" ]]; then
    prepare_sim_vendor
  fi
  log "Running unit tests on simulator $udid"
  xcodebuild \
    -workspace "$WORKSPACE" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -destination "platform=iOS Simulator,id=$udid" \
    -derivedDataPath "$DD_SIM" \
    CODE_SIGNING_ALLOWED=NO \
    LIBRARY_SEARCH_PATHS="$SIM_VENDOR/lib \$(inherited)" \
    FRAMEWORK_SEARCH_PATHS="$SIM_VENDOR/Frameworks \$(inherited)" \
    -only-testing:beijingTests \
    test
  finalize_simulator_app
}

case "$COMMAND" in
  prepare) prepare ;;
  json-test) prepare; json_test ;;
  build-device) prepare; build_device ;;
  build-simulator) prepare; build_simulator ;;
  test) prepare; json_test; build_simulator; unit_test ;;
  all)
    prepare
    json_test
    build_device
    build_simulator
    unit_test
    run_simulator
    ;;
  *)
    echo "usage: $0 [prepare|json-test|build-device|build-simulator|test|all]" >&2
    exit 2
    ;;
esac

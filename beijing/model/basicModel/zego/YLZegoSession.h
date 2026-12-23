#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YLZegoSession : NSObject

+ (instancetype)shared;

@property (nonatomic, assign, readonly) BOOL imUsesZego;
@property (nonatomic, assign) int activeRoomId;
@property (nonatomic, assign) int activePeerId;
@property (nonatomic, assign) int activeChatType;
@property (nonatomic, copy, nullable) NSString *activeProvider;

- (void)refreshIMConfig:(void (^ _Nullable)(BOOL zego))done;
- (void)startCapabilityReports;
- (void)stopCapabilityReports;
- (void)rememberRoom:(int)roomId provider:(NSString *)provider peerId:(int)peerId chatType:(int)chatType;
- (BOOL)hasProviderForRoom:(int)roomId;
- (void)resolveRoom:(int)roomId peerId:(int)peerId chatType:(int)chatType done:(void (^)(BOOL resolved, BOOL zego))done;
- (BOOL)roomUsesZego:(int)roomId;
- (void)queryRoomState:(int)roomId done:(void (^)(NSDictionary * _Nullable state))done;
- (void)fetchRoomSign:(int)roomId done:(void (^)(NSDictionary * _Nullable sign))done;
- (void)fetchRoomSign:(int)roomId result:(void (^)(NSDictionary * _Nullable sign, NSString * _Nullable message))done;
- (void)queryMansionRoomState:(int)mansionRoomId done:(void (^)(NSDictionary * _Nullable state))done;
- (void)fetchMansionRoomSign:(int)mansionRoomId result:(void (^)(NSDictionary * _Nullable sign, NSString * _Nullable message))done;
- (void)waitUntilMansionReady:(int)mansionRoomId timeout:(BOOL)timeout done:(void (^)(BOOL ready, NSString * _Nullable message))done;
- (void)waitUntilReady:(int)roomId done:(void (^)(BOOL ready, NSString * _Nullable message))done;
- (void)cancelWait;

/// 续签用：只取 Token，不弹提示。1v1 的 mansionRoomId 传 0；失败回调 nil
- (void)fetchToken:(int)roomId mansionRoomId:(int)mansionRoomId done:(void (^)(NSString * _Nullable token))done;

/// 通话计时：单调时钟（含休眠），同一房间重复调用 startClock 不归零
- (void)startClock:(int)roomId;
/// 已通话秒数，不是当前计时的房间返回 -1
- (NSInteger)elapsedForRoom:(int)roomId;
/// 查服务端已计时秒数，房主也可查各主播的房间；失败不回调
- (void)fetchElapsed:(int)roomId done:(void (^)(NSInteger elapsed))done;
/// 按服务端计时校准，偏差不足 2 秒不动
- (void)syncClock:(int)roomId;

/// 挂断必达：先落盘再请求，服务端确认后才删除，失败自动重试。1v1 的 mansionRoomId 传 0，房主关房的 roomId 传 0。
/// done 只对应首次请求，无论成败都会回调
- (void)submitHangup:(int)roomId mansionRoomId:(int)mansionRoomId done:(void (^ _Nullable)(void))done;
/// WSS 登录成功后调用：续发上次没送达的挂断
- (void)flushHangups;

@end

NS_ASSUME_NONNULL_END

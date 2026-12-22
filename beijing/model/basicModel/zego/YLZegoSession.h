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

@end

NS_ASSUME_NONNULL_END

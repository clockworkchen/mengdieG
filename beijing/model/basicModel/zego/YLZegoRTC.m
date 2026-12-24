#import "YLZegoRTC.h"
#import "YLZegoSession.h"
#import <SVProgressHUD.h>
#import <TargetConditionals.h>
#import <ZegoExpressEngine/ZegoExpressEngine.h>

@interface YLZegoRTC () <ZegoEventHandler>
@property (nonatomic, assign) BOOL engineReady;
@property (nonatomic, assign) unsigned int appId;
@property (nonatomic, copy) NSString *roomId;
@property (nonatomic, copy) NSString *publishStreamId;
@property (nonatomic, copy) NSString *remoteStreamId;
@property (nonatomic, weak) UIView *remoteView;
@property (nonatomic, assign) BOOL video;
@property (nonatomic, assign) BOOL mansion;
@property (nonatomic, assign) int mansionRoomId;
@property (nonatomic, assign) BOOL frontCamera;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSString *> *streamByUser;
@property (nonatomic, strong) NSMutableDictionary<NSString *, UIView *> *viewByUser;
- (void)fetchMansionSign:(int)mansionRoomId attempt:(int)attempt isVideo:(BOOL)isVideo localView:(UIView *)localView success:(void (^)(void))success fail:(void (^)(NSString *))fail;
@end

@implementation YLZegoRTC

+ (instancetype)shared {
    static YLZegoRTC *rtc;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        rtc = [YLZegoRTC new];
        rtc.streamByUser = [NSMutableDictionary dictionary];
        rtc.viewByUser = [NSMutableDictionary dictionary];
        rtc.frontCamera = YES;
    });
    return rtc;
}

- (void)ensureEngine:(unsigned int)appId {
    if (self.engineReady && self.appId == appId) {
        return;
    }
    if (self.engineReady) {
        [ZegoExpressEngine destroyEngine:nil];
        self.engineReady = NO;
    }
    ZegoEngineProfile *profile = [ZegoEngineProfile new];
    profile.appID = appId;
    profile.scenario = ZegoScenarioStandardVideoCall;
    [ZegoExpressEngine createEngineWithProfile:profile eventHandler:self];
#if TARGET_OS_SIMULATOR
    ZegoCustomAudioConfig *audioConfig = [ZegoCustomAudioConfig new];
    audioConfig.sourceType = ZegoAudioSourceTypeCustom;
    [[ZegoExpressEngine sharedEngine] enableCustomAudioIO:YES config:audioConfig];
    [[ZegoExpressEngine sharedEngine] enableAudioCaptureDevice:NO];
    [[ZegoExpressEngine sharedEngine] muteAllPlayStreamAudio:YES];
#endif
    self.appId = appId;
    self.engineReady = YES;
}

- (void)joinRoom:(int)roomId peerId:(int)peerId isVideo:(BOOL)isVideo localView:(UIView *)localView remoteView:(UIView *)remoteView success:(void (^)(void))success fail:(void (^)(NSString *))fail {
    self.mansion = NO;
    self.video = isVideo;
    self.remoteView = remoteView;
    __weak typeof(self) weakSelf = self;
    [[YLZegoSession shared] waitUntilReady:roomId done:^(BOOL ready, NSString *message) {
        if (!ready) {
            if (fail) fail(message ?: @"通话未接通");
            return;
        }
        [[YLZegoSession shared] fetchRoomSign:roomId done:^(NSDictionary *sign) {
            [weakSelf enterRoom:sign roomId:roomId peerId:peerId isVideo:isVideo localView:localView success:success fail:fail];
        }];
    }];
}

- (void)joinMansionRoom:(int)mansionRoomId isVideo:(BOOL)isVideo localView:(UIView *)localView waitForever:(BOOL)waitForever success:(void (^)(void))success fail:(void (^)(NSString *))fail {
    self.mansion = YES;
    self.mansionRoomId = mansionRoomId;
    self.video = isVideo;
    self.remoteView = nil;
    self.remoteStreamId = nil;
    [self.streamByUser removeAllObjects];
    [self.viewByUser removeAllObjects];
    __weak typeof(self) weakSelf = self;
    [[YLZegoSession shared] waitUntilMansionReady:mansionRoomId timeout:!waitForever done:^(BOOL ready, NSString *message) {
        if (!ready) {
            if (fail) fail(message ?: @"通话未接通");
            return;
        }
        [weakSelf fetchMansionSign:mansionRoomId attempt:0 isVideo:isVideo localView:localView success:success fail:fail];
    }];
}

- (void)fetchMansionSign:(int)mansionRoomId attempt:(int)attempt isVideo:(BOOL)isVideo localView:(UIView *)localView success:(void (^)(void))success fail:(void (^)(NSString *))fail {
    __weak typeof(self) weakSelf = self;
    [[YLZegoSession shared] fetchMansionRoomSign:mansionRoomId result:^(NSDictionary *sign, NSString *signMessage) {
        if (sign) {
            NSLog(@"mansion zego sign room=%@ stream=%@ user=%@", sign[@"roomId"], sign[@"streamId"], sign[@"userId"]);
            [weakSelf enterRoom:sign roomId:mansionRoomId peerId:0 isVideo:isVideo localView:localView success:success fail:fail];
            return;
        }
        if (attempt < 5) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [weakSelf fetchMansionSign:mansionRoomId attempt:attempt + 1 isVideo:isVideo localView:localView success:success fail:fail];
            });
            return;
        }
        if (fail) fail(signMessage ?: @"ZEGO 取签失败");
    }];
}

- (void)onRoomTokenWillExpire:(int)remainTimeInSecond roomID:(NSString *)roomID {
    NSLog(@"zego token will expire room=%@ remain=%d", roomID, remainTimeInSecond);
    BOOL mansion = self.mansion && self.mansionRoomId > 0;
    int roomId = mansion ? 0 : [YLZegoSession shared].activeRoomId;
    if (mansion || roomId > 0) {
        [self renewToken:roomID roomId:roomId mansionRoomId:mansion ? self.mansionRoomId : 0];
    }
}

// ZEGO only notifies once, so retry every 3s until renewed or the room is left
- (void)renewToken:(NSString *)rtcRoom roomId:(int)roomId mansionRoomId:(int)mansionRoomId {
    if (!self.engineReady || ![rtcRoom isEqualToString:self.roomId]) {
        return;
    }
    [[YLZegoSession shared] fetchToken:roomId mansionRoomId:mansionRoomId done:^(NSString *token) {
        if (!self.engineReady || ![rtcRoom isEqualToString:self.roomId]) {
            return;
        }
        if (token) {
            [[ZegoExpressEngine sharedEngine] renewToken:token roomID:rtcRoom];
            return;
        }
        NSLog(@"zego token renew failed room=%@, retry in 3s", rtcRoom);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self renewToken:rtcRoom roomId:roomId mansionRoomId:mansionRoomId];
        });
    }];
}

- (void)enterRoom:(NSDictionary *)sign roomId:(int)roomId peerId:(int)peerId isVideo:(BOOL)isVideo localView:(UIView *)localView success:(void (^)(void))success fail:(void (^)(NSString *))fail {
    if (!sign) {
        if (fail) fail(@"ZEGO 取签失败");
        return;
    }
    unsigned int appId = (unsigned int)[sign[@"appId"] unsignedIntValue];
    NSString *token = [NSString stringWithFormat:@"%@", sign[@"rtcToken"] ?: @""];
    NSString *rtcRoom = [NSString stringWithFormat:@"%@", sign[@"roomId"] ?: @""];
    NSString *userId = [NSString stringWithFormat:@"%@", sign[@"userId"] ?: @""];
    NSString *streamId = [NSString stringWithFormat:@"%@", sign[@"streamId"] ?: @""];
    if (appId == 0 || token.length == 0 || rtcRoom.length == 0 || streamId.length == 0) {
        if (fail) fail(@"ZEGO 凭证不完整");
        return;
    }
    [self ensureEngine:appId];
    self.roomId = rtcRoom;
    self.publishStreamId = streamId;
    self.frontCamera = YES;
    if (!self.mansion && peerId > 0) {
        self.remoteStreamId = [NSString stringWithFormat:@"%@_%d", rtcRoom, peerId];
    }
    ZegoUser *user = [ZegoUser userWithUserID:userId];
    ZegoRoomConfig *config = [ZegoRoomConfig defaultConfig];
    config.token = token;
    config.isUserStatusNotify = YES;
    __weak typeof(self) weakSelf = self;
    [[ZegoExpressEngine sharedEngine] loginRoom:rtcRoom user:user config:config callback:^(int errorCode, NSDictionary *extendedData) {
        NSLog(@"zego loginRoom room=%@ user=%@ code=%d", rtcRoom, userId, errorCode);
        if (errorCode != 0) {
            if (fail) fail([NSString stringWithFormat:@"ZEGO 进房失败 %d", errorCode]);
            return;
        }
        ZegoExpressEngine *engine = [ZegoExpressEngine sharedEngine];
#if TARGET_OS_SIMULATOR
        [engine enableAudioCaptureDevice:NO];
        [engine mutePublishStreamAudio:YES];
#else
        [engine mutePublishStreamAudio:NO];
#endif
        [engine enableCamera:isVideo];
        [engine mutePublishStreamVideo:!isVideo];
        [engine useFrontCamera:YES];
        if (isVideo && localView) {
            ZegoCanvas *canvas = [ZegoCanvas canvasWithView:localView];
            canvas.viewMode = ZegoViewModeAspectFill;
            [engine startPreview:canvas];
        }
        [engine startPublishingStream:streamId];
#if !TARGET_OS_SIMULATOR
        [engine setAudioRouteToSpeaker:YES];
#endif
        NSLog(@"zego publishing stream=%@", streamId);
        if (weakSelf.mansion) {
            [weakSelf replayKnownRemoteUsers];
        }
        if (success) success();
    }];
}

- (void)attachRemoteView:(UIView *)remoteView {
    self.remoteView = remoteView;
    if (self.remoteStreamId.length == 0) {
        return;
    }
    [self playStream:self.remoteStreamId view:self.video ? remoteView : nil];
}

- (void)playRemoteUser:(NSString *)userId view:(UIView *)view {
    if (userId.length == 0) {
        return;
    }
    if (view) {
        self.viewByUser[userId] = view;
    }
    NSString *streamId = self.streamByUser[userId];
    if (streamId.length == 0) {
        return;
    }
    [self playStream:streamId view:self.video ? view : nil];
}

- (void)playStream:(NSString *)streamId view:(UIView *)view {
    if (streamId.length == 0) {
        return;
    }
    ZegoCanvas *canvas = view ? [ZegoCanvas canvasWithView:view] : nil;
    canvas.viewMode = ZegoViewModeAspectFill;
#if TARGET_OS_SIMULATOR
    [[ZegoExpressEngine sharedEngine] mutePlayStreamAudio:YES streamID:streamId];
#endif
    [[ZegoExpressEngine sharedEngine] startPlayingStream:streamId canvas:canvas];
}

- (void)replayKnownRemoteUsers {
    for (NSString *userId in self.streamByUser.allKeys) {
        [self playRemoteUser:userId view:self.viewByUser[userId]];
    }
}

- (void)muteLocalAudio:(BOOL)mute {
    [[ZegoExpressEngine sharedEngine] mutePublishStreamAudio:mute];
}

- (void)muteRemoteUser:(NSString *)userId mute:(BOOL)mute {
    NSString *streamId = self.streamByUser[userId];
    if (streamId.length == 0) {
        return;
    }
    [[ZegoExpressEngine sharedEngine] mutePlayStreamAudio:mute streamID:streamId];
}

- (void)muteLocalVideo:(BOOL)mute {
    [[ZegoExpressEngine sharedEngine] mutePublishStreamVideo:mute];
    [[ZegoExpressEngine sharedEngine] enableCamera:!mute];
}

- (void)setSpeaker:(BOOL)speaker {
    [[ZegoExpressEngine sharedEngine] setAudioRouteToSpeaker:speaker];
}

- (void)switchCamera {
    self.frontCamera = !self.frontCamera;
    [[ZegoExpressEngine sharedEngine] useFrontCamera:self.frontCamera];
}

- (void)leaveRoom {
    [[YLZegoSession shared] cancelWait];
    if (!self.engineReady) {
        [self.streamByUser removeAllObjects];
        [self.viewByUser removeAllObjects];
        return;
    }
    ZegoExpressEngine *engine = [ZegoExpressEngine sharedEngine];
    [engine stopPublishingStream];
    [engine stopPreview];
    NSMutableSet *streams = [NSMutableSet setWithArray:self.streamByUser.allValues];
    if (self.remoteStreamId.length) {
        [streams addObject:self.remoteStreamId];
    }
    for (NSString *streamId in streams) {
        [engine stopPlayingStream:streamId];
    }
    if (self.roomId.length) {
        [engine logoutRoom:self.roomId];
    }
    self.roomId = nil;
    self.remoteStreamId = nil;
    self.publishStreamId = nil;
    self.mansion = NO;
    self.mansionRoomId = 0;
    [self.streamByUser removeAllObjects];
    [self.viewByUser removeAllObjects];
}

// 只提示不挂断：SDK 会自动重连，久断由服务端结算、页面轮询退出
- (void)onRoomStateChanged:(ZegoRoomStateChangedReason)reason errorCode:(int)errorCode extendedData:(NSDictionary *)extendedData roomID:(NSString *)roomID {
    NSLog(@"zego room state room=%@ reason=%lu code=%d", roomID, (unsigned long)reason, errorCode);
    if (![roomID isEqualToString:self.roomId]) {
        return;
    }
    if (reason == ZegoRoomStateChangedReasonReconnecting) {
        [SVProgressHUD showInfoWithStatus:@"网络已断开，正在重连…"];
    } else if (reason == ZegoRoomStateChangedReasonReconnected) {
        [SVProgressHUD showSuccessWithStatus:@"网络已恢复"];
    } else if (reason == ZegoRoomStateChangedReasonReconnectFailed || reason == ZegoRoomStateChangedReasonKickOut) {
        [SVProgressHUD showInfoWithStatus:@"通话连接已断开"];
    }
}

- (void)onRoomStreamUpdate:(ZegoUpdateType)updateType streamList:(NSArray<ZegoStream *> *)streamList extendedData:(NSDictionary *)extendedData roomID:(NSString *)roomID {
    for (ZegoStream *stream in streamList) {
        if ([stream.streamID isEqualToString:self.publishStreamId]) {
            continue;
        }
        NSString *userId = stream.user.userID ?: @"";
        if (self.mansion) {
            NSString *suffix = [[stream.streamID componentsSeparatedByString:@"_"] lastObject];
            if (suffix.intValue > 0) {
                userId = suffix;
            }
        }
        if (updateType == ZegoUpdateTypeAdd) {
            NSLog(@"zego remote stream %@ user=%@", stream.streamID, userId);
            if (userId.length) {
                self.streamByUser[userId] = stream.streamID;
            }
            if (self.mansion) {
                [self playRemoteUser:userId view:self.viewByUser[userId]];
            } else {
                self.remoteStreamId = stream.streamID;
                [self attachRemoteView:self.remoteView];
            }
            if ([self.delegate respondsToSelector:@selector(zegoRemoteUserJoined:)]) {
                [self.delegate zegoRemoteUserJoined:userId];
            }
        } else if (updateType == ZegoUpdateTypeDelete) {
            [[ZegoExpressEngine sharedEngine] stopPlayingStream:stream.streamID];
            if (userId.length) {
                [self.streamByUser removeObjectForKey:userId];
            }
            if ([self.delegate respondsToSelector:@selector(zegoRemoteUserLeft:)]) {
                [self.delegate zegoRemoteUserLeft:userId];
            }
        }
    }
}

@end

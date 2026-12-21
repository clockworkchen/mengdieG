#import "YLZegoRTC.h"
#import "YLZegoSession.h"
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
@end

@implementation YLZegoRTC

+ (instancetype)shared {
    static YLZegoRTC *rtc;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        rtc = [YLZegoRTC new];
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
    self.video = isVideo;
    self.remoteView = remoteView;
    __weak typeof(self) weakSelf = self;
    [[YLZegoSession shared] waitUntilReady:roomId done:^(BOOL ready, NSString *message) {
        if (!ready) {
            if (fail) fail(message ?: @"通话未接通");
            return;
        }
        [[YLZegoSession shared] fetchRoomSign:roomId done:^(NSDictionary *sign) {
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
            [weakSelf ensureEngine:appId];
            weakSelf.roomId = rtcRoom;
            weakSelf.publishStreamId = streamId;
            weakSelf.remoteStreamId = [NSString stringWithFormat:@"%@_%d", rtcRoom, peerId];
            ZegoUser *user = [ZegoUser userWithUserID:userId];
            ZegoRoomConfig *config = [ZegoRoomConfig defaultConfig];
            config.token = token;
            config.isUserStatusNotify = YES;
            [[ZegoExpressEngine sharedEngine] loginRoom:rtcRoom user:user config:config callback:^(int errorCode, NSDictionary *extendedData) {
                NSLog(@"zego loginRoom room=%@ user=%@ code=%d", rtcRoom, userId, errorCode);
                if (errorCode != 0) {
                    if (fail) fail([NSString stringWithFormat:@"ZEGO 进房失败 %d", errorCode]);
                    return;
                }
                ZegoExpressEngine *engine = [ZegoExpressEngine sharedEngine];
#if TARGET_OS_SIMULATOR
                // Simulator RemoteIO init can abort both clients with an audio RPC timeout.
                [engine enableAudioCaptureDevice:NO];
                [engine mutePublishStreamAudio:YES];
#else
                [engine mutePublishStreamAudio:NO];
#endif
                [engine enableCamera:isVideo];
                [engine mutePublishStreamVideo:!isVideo];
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
                if (success) success();
            }];
        }];
    }];
}

- (void)attachRemoteView:(UIView *)remoteView {
    self.remoteView = remoteView;
    if (self.remoteStreamId.length == 0) {
        return;
    }
    ZegoCanvas *canvas = self.video && remoteView ? [ZegoCanvas canvasWithView:remoteView] : nil;
    canvas.viewMode = ZegoViewModeAspectFill;
#if TARGET_OS_SIMULATOR
    [[ZegoExpressEngine sharedEngine] mutePlayStreamAudio:YES streamID:self.remoteStreamId];
#endif
    [[ZegoExpressEngine sharedEngine] startPlayingStream:self.remoteStreamId canvas:canvas];
}

- (void)muteLocalAudio:(BOOL)mute {
    [[ZegoExpressEngine sharedEngine] mutePublishStreamAudio:mute];
}

- (void)muteLocalVideo:(BOOL)mute {
    [[ZegoExpressEngine sharedEngine] mutePublishStreamVideo:mute];
    [[ZegoExpressEngine sharedEngine] enableCamera:!mute];
}

- (void)setSpeaker:(BOOL)speaker {
    [[ZegoExpressEngine sharedEngine] setAudioRouteToSpeaker:speaker];
}

- (void)leaveRoom {
    [[YLZegoSession shared] cancelWait];
    if (!self.engineReady) {
        return;
    }
    ZegoExpressEngine *engine = [ZegoExpressEngine sharedEngine];
    [engine stopPublishingStream];
    [engine stopPreview];
    if (self.remoteStreamId.length) {
        [engine stopPlayingStream:self.remoteStreamId];
    }
    if (self.roomId.length) {
        [engine logoutRoom:self.roomId];
    }
    self.roomId = nil;
    self.remoteStreamId = nil;
    self.publishStreamId = nil;
}

- (void)onRoomStreamUpdate:(ZegoUpdateType)updateType streamList:(NSArray<ZegoStream *> *)streamList extendedData:(NSDictionary *)extendedData roomID:(NSString *)roomID {
    for (ZegoStream *stream in streamList) {
        if ([stream.streamID isEqualToString:self.publishStreamId]) {
            continue;
        }
        if (updateType == ZegoUpdateTypeAdd) {
            NSLog(@"zego remote stream %@", stream.streamID);
            self.remoteStreamId = stream.streamID;
            [self attachRemoteView:self.remoteView];
            if ([self.delegate respondsToSelector:@selector(zegoRemoteUserJoined:)]) {
                [self.delegate zegoRemoteUserJoined:stream.user.userID];
            }
        } else if (updateType == ZegoUpdateTypeDelete) {
            [[ZegoExpressEngine sharedEngine] stopPlayingStream:stream.streamID];
            if ([self.delegate respondsToSelector:@selector(zegoRemoteUserLeft:)]) {
                [self.delegate zegoRemoteUserLeft:stream.user.userID];
            }
        }
    }
}

@end

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol YLZegoRTCDelegate <NSObject>
- (void)zegoRemoteUserJoined:(NSString *)userId;
- (void)zegoRemoteUserLeft:(NSString *)userId;
- (void)zegoCallFailed:(NSString *)message;
@end

@interface YLZegoRTC : NSObject

+ (instancetype)shared;

@property (nonatomic, weak, nullable) id<YLZegoRTCDelegate> delegate;

- (void)joinRoom:(int)roomId
          peerId:(int)peerId
         isVideo:(BOOL)isVideo
       localView:(UIView * _Nullable)localView
      remoteView:(UIView * _Nullable)remoteView
         success:(void (^)(void))success
            fail:(void (^)(NSString *message))fail;
- (void)joinMansionRoom:(int)mansionRoomId
                isVideo:(BOOL)isVideo
              localView:(UIView * _Nullable)localView
            waitForever:(BOOL)waitForever
                success:(void (^)(void))success
                   fail:(void (^)(NSString *message))fail;
- (void)attachRemoteView:(UIView *)remoteView;
- (void)playRemoteUser:(NSString *)userId view:(UIView * _Nullable)view;
- (void)muteLocalAudio:(BOOL)mute;
- (void)muteRemoteUser:(NSString *)userId mute:(BOOL)mute;
- (void)muteLocalVideo:(BOOL)mute;
- (void)setSpeaker:(BOOL)speaker;
- (void)switchCamera;
- (void)leaveRoom;

@end

NS_ASSUME_NONNULL_END

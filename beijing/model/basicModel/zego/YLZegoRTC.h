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
- (void)attachRemoteView:(UIView *)remoteView;
- (void)muteLocalAudio:(BOOL)mute;
- (void)muteLocalVideo:(BOOL)mute;
- (void)setSpeaker:(BOOL)speaker;
- (void)leaveRoom;

@end

NS_ASSUME_NONNULL_END

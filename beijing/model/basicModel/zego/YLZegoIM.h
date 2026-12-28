#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YLZegoIMMessage : NSObject
@property (nonatomic, copy) NSString *text;
@property (nonatomic, assign) BOOL outgoing;
@property (nonatomic, assign) long long messageID;
@property (nonatomic, strong) NSDate *timestamp;
@end

@interface YLZegoIMConversation : NSObject
@property (nonatomic, copy) NSString *conversationId;
@property (nonatomic, assign) NSInteger peerUserId;
@property (nonatomic, copy) NSString *lastText;
@property (nonatomic, assign) NSInteger unread;
@property (nonatomic, strong, nullable) NSDate *timestamp;
@end

@interface YLZegoIM : NSObject

+ (instancetype)shared;

@property (nonatomic, assign, readonly) BOOL loggedIn;

- (void)loginWithSuccess:(void (^ _Nullable)(void))success fail:(void (^ _Nullable)(NSString *message))fail;
- (void)logout;
- (void)sendText:(NSString *)text toPeerUserId:(NSInteger)peerUserId done:(void (^)(BOOL ok, NSString * _Nullable message))done;
- (void)historyWithPeerUserId:(NSInteger)peerUserId done:(void (^)(NSArray<YLZegoIMMessage *> *messages))done;
- (void)conversations:(void (^)(NSArray<YLZegoIMConversation *> *items))done;
- (void)clearUnreadWithPeerUserId:(NSInteger)peerUserId;
- (void)totalUnread:(void (^)(NSInteger count))done;
- (void)deleteConversationWithPeerUserId:(NSInteger)peerUserId;

@end

FOUNDATION_EXPORT NSNotificationName const YLZegoIMDidReceiveMessageNotification;

NS_ASSUME_NONNULL_END

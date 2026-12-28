#import "YLZegoIM.h"
#import "APIManager.h"
#import "DefineConstants.h"
#import "YLUserDefault.h"
#import <ZIM/ZIM.h>

NSNotificationName const YLZegoIMDidReceiveMessageNotification = @"YLZegoIMDidReceiveMessageNotification";

@implementation YLZegoIMMessage
@end

@implementation YLZegoIMConversation
@end

@interface YLZegoIM () <ZIMEventHandler>
@property (nonatomic, assign, readwrite) BOOL loggedIn;
@property (nonatomic, strong) ZIM *zim;
@end

@implementation YLZegoIM

+ (instancetype)shared {
    static YLZegoIM *im;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        im = [YLZegoIM new];
    });
    return im;
}

- (NSString *)peerConversationId:(NSInteger)peerUserId {
    return [NSString stringWithFormat:@"%ld", (long)peerUserId + 10000];
}

- (YLZegoIMMessage *)wrap:(ZIMMessage *)message {
    YLZegoIMMessage *item = [YLZegoIMMessage new];
    item.outgoing = message.direction == ZIMMessageDirectionSend;
    item.messageID = message.messageID;
    item.timestamp = [NSDate dateWithTimeIntervalSince1970:message.timestamp / 1000.0];
    if ([message isKindOfClass:[ZIMTextMessage class]]) {
        item.text = ((ZIMTextMessage *)message).message;
    } else {
        item.text = @"[暂不支持的消息]";
    }
    return item;
}

- (void)loginWithSuccess:(void (^)(void))success fail:(void (^)(NSString *))fail {
    int uid = [YLUserDefault userDefault].t_id;
    NSString *url = [NSString stringWithFormat:@"%@/app/getZegoImToken.html", INTERFACEADDRESS];
    [APIManager requestWithChatPath:url Param:@{@"userId": @(uid)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        NSDictionary *object = dataBody[@"m_object"];
        if (code != 1 || ![object isKindOfClass:[NSDictionary class]]) {
            if (fail) fail([NSString stringWithFormat:@"%@", dataBody[@"m_strMessage"] ?: @"ZIM 取签失败"]);
            return;
        }
        unsigned int appId = (unsigned int)[object[@"appId"] unsignedIntValue];
        NSString *userId = [NSString stringWithFormat:@"%@", object[@"userId"] ?: @""];
        NSString *token = [NSString stringWithFormat:@"%@", object[@"imToken"] ?: @""];
        if (appId == 0 || userId.length == 0 || token.length == 0) {
            if (fail) fail(@"ZIM 凭证不完整");
            return;
        }
        if (!self.zim) {
            ZIMAppConfig *config = [ZIMAppConfig new];
            config.appID = appId;
            self.zim = [ZIM createWithAppConfig:config];
            [self.zim setEventHandler:self];
        }
        ZIMLoginConfig *login = [ZIMLoginConfig new];
        login.token = token;
        [self.zim loginWithUserID:userId config:login callback:^(ZIMError *errorInfo) {
            dispatch_async(dispatch_get_main_queue(), ^{
                if (errorInfo.code != 0) {
                    self.loggedIn = NO;
                    if (fail) fail(errorInfo.message ?: @"ZIM 登录失败");
                    return;
                }
                self.loggedIn = YES;
                NSLog(@"ZIM login ok user=%@", userId);
                if (success) success();
            });
        }];
    } failed:^(NSString *error) {
        if (fail) fail(@"ZIM 取签网络失败");
    }];
}

- (void)logout {
    self.loggedIn = NO;
    [self.zim logout];
}

- (void)sendText:(NSString *)text toPeerUserId:(NSInteger)peerUserId done:(void (^)(BOOL, NSString * _Nullable))done {
    if (!self.loggedIn || text.length == 0) {
        done(NO, @"ZIM 未登录");
        return;
    }
    ZIMTextMessage *message = [[ZIMTextMessage alloc] initWithMessage:text];
    ZIMMessageSendConfig *config = [ZIMMessageSendConfig new];
    [self.zim sendMessage:message toConversationID:[self peerConversationId:peerUserId] conversationType:ZIMConversationTypePeer config:config notification:nil callback:^(ZIMMessage *sent, ZIMError *errorInfo) {
        dispatch_async(dispatch_get_main_queue(), ^{
            done(errorInfo.code == 0, errorInfo.code == 0 ? nil : (errorInfo.message ?: @"发送失败"));
        });
    }];
}

- (void)historyWithPeerUserId:(NSInteger)peerUserId done:(void (^)(NSArray<YLZegoIMMessage *> *))done {
    if (!self.loggedIn) {
        done(@[]);
        return;
    }
    ZIMMessageQueryConfig *config = [ZIMMessageQueryConfig new];
    config.count = 50;
    config.reverse = YES;
    [self.zim queryHistoryMessageByConversationID:[self peerConversationId:peerUserId] conversationType:ZIMConversationTypePeer config:config callback:^(NSString *conversationID, ZIMConversationType conversationType, NSArray<ZIMMessage *> *messageList, ZIMError *errorInfo) {
        NSMutableArray *items = [NSMutableArray array];
        for (ZIMMessage *message in messageList) {
            [items addObject:[self wrap:message]];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            done(items);
        });
    }];
}

- (void)conversations:(void (^)(NSArray<YLZegoIMConversation *> *))done {
    if (!self.loggedIn) {
        done(@[]);
        return;
    }
    ZIMConversationQueryConfig *config = [ZIMConversationQueryConfig new];
    config.count = 100;
    [self.zim queryConversationListWithConfig:config callback:^(NSArray<ZIMConversation *> *conversationList, ZIMError *errorInfo) {
        NSMutableArray *items = [NSMutableArray array];
        for (ZIMConversation *conversation in conversationList) {
            if (conversation.type != ZIMConversationTypePeer) {
                continue;
            }
            NSInteger imId = conversation.conversationID.integerValue;
            if (imId < 10001) {
                continue;
            }
            YLZegoIMConversation *item = [YLZegoIMConversation new];
            item.conversationId = conversation.conversationID;
            item.peerUserId = imId;
            item.unread = conversation.unreadMessageCount;
            if ([conversation.lastMessage isKindOfClass:[ZIMTextMessage class]]) {
                item.lastText = ((ZIMTextMessage *)conversation.lastMessage).message;
            }
            if (conversation.lastMessage) {
                item.timestamp = [NSDate dateWithTimeIntervalSince1970:conversation.lastMessage.timestamp / 1000.0];
            }
            [items addObject:item];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            done(items);
        });
    }];
}

- (void)clearUnreadWithPeerUserId:(NSInteger)peerUserId {
    if (!self.loggedIn || !self.zim || peerUserId <= 0) {
        return;
    }
    [self.zim clearConversationUnreadMessageCount:[self peerConversationId:peerUserId] conversationType:ZIMConversationTypePeer callback:^(NSString *conversationID, ZIMConversationType conversationType, ZIMError *errorInfo) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
        });
    }];
}

- (void)totalUnread:(void (^)(NSInteger count))done {
    if (!self.loggedIn || !self.zim) {
        if (done) {
            done(0);
        }
        return;
    }
    ZIMConversationTotalUnreadMessageCountQueryConfig *config = [ZIMConversationTotalUnreadMessageCountQueryConfig new];
    [self.zim queryConversationTotalUnreadMessageCountWithConfig:config callback:^(unsigned int unreadMessageCount, ZIMError *errorInfo) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (done) {
                done(errorInfo.code == 0 ? (NSInteger)unreadMessageCount : 0);
            }
        });
    }];
}

- (void)deleteConversationWithPeerUserId:(NSInteger)peerUserId {
    if (!self.loggedIn || !self.zim) {
        return;
    }
    NSString *conversationID = [self peerConversationId:peerUserId];
    ZIMMessageDeleteConfig *messageConfig = [ZIMMessageDeleteConfig new];
    messageConfig.isAlsoDeleteServerMessage = YES;
    [self.zim deleteAllMessageByConversationID:conversationID conversationType:ZIMConversationTypePeer config:messageConfig callback:^(NSString *deletedConversationID, ZIMConversationType conversationType, ZIMError *errorInfo) {
        ZIMConversationDeleteConfig *config = [ZIMConversationDeleteConfig new];
        config.isAlsoDeleteServerConversation = YES;
        [self.zim deleteConversation:conversationID conversationType:ZIMConversationTypePeer config:config callback:^(NSString *conversationID, ZIMConversationType conversationType, ZIMError *errorInfo) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
            });
        }];
    }];
}

- (void)zim:(ZIM *)zim messageReceivedWithResult:(ZIMMessageReceivedEventResult *)result {
    for (ZIMMessage *message in result.messageList) {
        YLZegoIMMessage *item = [self wrap:message];
        NSInteger peer = message.conversationID.integerValue;
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:YLZegoIMDidReceiveMessageNotification object:item userInfo:@{@"peerUserId": @(peer)}];
            [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
        });
    }
}

@end

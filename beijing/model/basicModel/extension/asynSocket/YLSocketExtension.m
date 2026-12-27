//
//  YLSocketExtension.m
//  beijing
//
//  Created by zhou last on 2018/7/26.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLSocketExtension.h"

#import "YLJsonExtension.h"
#import "UIAlertCon+Extension.h"
#import "NSString+Extension.h"
#import "YLAudioPlay.h"
#import "UIAlertCon+Extension.h"
#import "WelcomeViewController.h"
#import <SVProgressHUD.h>
#import "YLNetworkInterface.h"
#import "YLUserDefault.h"
#import "NSString+Util.h"
#import "YLHelpCenterController.h"
#import "DefineConstants.h"
#import "BaseView.h"
#import "AnchorMatchingViewController.h"
#import "UserChatLivingViewController.h"
#import "AnchorChatLivingViewController.h"
#import "BigLivingUserViewController.h"
#import "FullScreenNotView.h"
#import "VoiceManager.h"
#import "LXTAlertView.h"
#import "KJJPushHelper.h"
// iOS10注册APNs所需头文件
#ifdef NSFoundationVersionNumber_iOS_9_x_Max
#import <UserNotifications/UserNotifications.h>
#endif
#import "MansionVideoViewController.h"
#import "MansionCallMeViewController.h"
#import "YLZegoSession.h"
#import "YLZegoIM.h"


@interface YLSocketExtension () <NSURLSessionWebSocketDelegate>

@property (nonatomic ,strong) YLSocketBlock socketBlock;
@property (nonatomic, assign) BOOL      isUserChatLive;
@property (nonatomic, strong) NSURLSession *session;
@property (nonatomic, strong) NSURLSessionWebSocketTask *task;
@property (nonatomic, assign) BOOL online;
@property (nonatomic, assign) BOOL connecting;
@property (nonatomic, assign) NSInteger generation;
@property (nonatomic, assign) int connectNum;

@end

@implementation YLSocketExtension

#pragma mark ---- 实例
+ (id)shareInstance
{
    static YLSocketExtension *socket = nil;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (!socket) {
            socket = [YLSocketExtension new];
        }
    });
    
    return socket;
}

- (NSURLSession *)session {
    if (!_session) {
        NSURLSessionConfiguration *config = [NSURLSessionConfiguration defaultSessionConfiguration];
        _session = [NSURLSession sessionWithConfiguration:config delegate:self delegateQueue:[NSOperationQueue mainQueue]];
    }
    return _session;
}

- (void)sendText:(NSString *)text {
    if (!self.task || text.length == 0) {
        return;
    }
    NSURLSessionWebSocketMessage *message = [[NSURLSessionWebSocketMessage alloc] initWithString:text];
    [self.task sendMessage:message completionHandler:^(NSError *error) {
        if (error) {
            NSLog(@"wss send failed %@", error);
        }
    }];
}

- (void)connectHost {
    if ([YLUserDefault userDefault].t_id <= 0) {
        return;
    }
    NSString *token = [[NSUserDefaults standardUserDefaults] objectForKey:@"T_TOKEN"];
    if (token.length == 0) {
        return;
    }
    if (self.online || self.connecting) {
        return;
    }
    self.connecting = YES;
    NSInteger generation = ++self.generation;
    NSURL *url = [NSURL URLWithString:@"wss://api.uuim.tech/ws"];
    self.task = [self.session webSocketTaskWithURL:url];
    [self.task resume];
    NSLog(@"wss connecting uid=%d", [YLUserDefault userDefault].t_id);
    [self receiveForGeneration:generation];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (generation == self.generation && !self.online) {
            NSLog(@"wss login timeout");
            [self.task cancel];
            self.connecting = NO;
            [self scheduleReconnect];
        }
    });
}

- (void)receiveForGeneration:(NSInteger)generation {
    __weak typeof(self) weakSelf = self;
    [self.task receiveMessageWithCompletionHandler:^(NSURLSessionWebSocketMessage *message, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (generation != weakSelf.generation) {
                return;
            }
            if (error) {
                NSLog(@"wss closed %@", error);
                weakSelf.online = NO;
                weakSelf.connecting = NO;
                weakSelf.task = nil;
                [weakSelf scheduleReconnect];
                return;
            }
            NSString *text = message.string;
            if (text.length == 0 && message.data) {
                text = [[NSString alloc] initWithData:message.data encoding:NSUTF8StringEncoding];
            }
            [weakSelf handleSocketText:text];
            [weakSelf receiveForGeneration:generation];
        });
    }];
}

- (void)scheduleReconnect {
    if ([YLUserDefault userDefault].t_id <= 0) {
        return;
    }
    self.connectNum += 1;
    NSTimeInterval delay = self.connectNum > 10 ? 30 : MIN(30, pow(2, MIN(self.connectNum, 5)));
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(connectHost) object:nil];
    [self performSelector:@selector(connectHost) withObject:nil afterDelay:delay];
}

- (void)heartbeat {
    if (!self.online) {
        return;
    }
    [self sendText:@"0x11"];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(heartbeat) object:nil];
    [self performSelector:@selector(heartbeat) withObject:nil afterDelay:25];
}

- (void)reConnectSocketSixSecond {
    [self connectHost];
}

- (void)reConnectSocketFiveMinute {
    [self connectHost];
}

- (void)unReceivePingMessage {
    [self connectHost];
}

- (void)handleSocketText:(NSString *)str {
    if (str.length == 0) {
        return;
    }
    if ([str isEqualToString:@"01010"]) {
        return;
    }
    if ([str isEqualToString:@"0x11"]) {
        [self sendText:@"01010"];
        return;
    }
    NSDictionary *dic = [YLJsonExtension dictionaryWithJsonString:str];
    int mid = [dic[@"mid"] intValue];
    NSLog(@"___socket mid:%d", mid);
    if (mid == 30002 && [dic[@"state"] intValue] == 1) {
        self.online = YES;
        self.connecting = NO;
        self.connectNum = 0;
        NSLog(@"wss login ok");
        [[YLZegoSession shared] startCapabilityReports];
        [[YLZegoSession shared] flushHangups];
        [self heartbeat];
        return;
    }
    if (!self.online) {
        return;
    }
            if (mid == 30002) {
                //socket 登录成功
            } else if (mid == 30003) {
                //打招呼模拟消息
                [self sendMessage:dic];
                
            } else if(mid == 30004) {
                //用户连主播
                if ([dic allKeys].count != 0) {
                    int roomId = [dic[@"roomId"] intValue];
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"ISJIEDAN"];
                    
                    [self performSelector:@selector(stopVideoPlayer) withObject:nil afterDelay:29.0f];
                    
                    UIApplicationState state = [UIApplication sharedApplication].applicationState;
                    BOOL result = (state == UIApplicationStateBackground);
                    
                    BOOL connect = [YLUserDefault userDefault].connectOnLine;
                    
                    NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:dic];
                    [mutDic setObject:[SLHelper getNowTimeTimestamp] forKey:@"nowTime"];
                    [YLUserDefault saveDic:mutDic];
                    
                    if (!connect) {
                        if (!result) {
                            _isUserChatLive = YES;
                            
                            [YLUserDefault saveConnet:YES];

                            
                            //前端
                            [YLUserDefault saveAppOnBack:NO roomId:roomId socketOnLine:YES];
                            
                            UIViewController *controller = [SLHelper getCurrentVC];
                            //如果当前主播正在速配，则要先关闭速配，在弹出视频接受页面
                            if ([controller isKindOfClass:[AnchorMatchingViewController class]]) {
                                AnchorMatchingViewController *matchingVC = (AnchorMatchingViewController *)controller;
                                //退出速配
                                [matchingVC clickedCancelBtn];
                                NSLog(@"______bug测试-socket-1111111111111");
                                [self performSelector:@selector(curControllerPresentVC:) withObject:dic afterDelay:1.0];
                            }
                            //如果当前用户正在观看直播，则要先关闭直播界面，在弹出视频接受页面
                            else if ([controller isKindOfClass:[BigLivingUserViewController class]]) {
                                BigLivingUserViewController *bigLivingVC = (BigLivingUserViewController *)controller;
                                
                                
                                [bigLivingVC postDataLogoutRoom];
                                NSLog(@"______bug测试-socket-222222222222222");
                                [self performSelector:@selector(curControllerPresentVC:) withObject:dic afterDelay:1.0];
                            }
                            else {
                                //直接present
                                NSLog(@"______bug测试-socket-3333333333333333");
                                [self curControllerPresentVC:dic];
                            }
                            [[YLAudioPlay shareInstance] callPlay];
                            [[YLAudioPlay shareInstance] startAlertSound];

                        }else{
                            //后台
                            [YLUserDefault saveAppOnBack:YES roomId:roomId socketOnLine:YES];
                            [self addlocalNotificationForNewVersion:@"有视频电话"];
                            [[YLAudioPlay shareInstance] callPlay];
                            [[YLAudioPlay shareInstance] startAlertSound];
                        }
                    }
                }
            } else if (mid == 30005) {
                //视频挂断
                NSLog(@"视频挂断——————30005");
                NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:[YLUserDefault userDefault].socketdic];
                [mutDic setObject:@"" forKey:@"roomId"];
                [YLUserDefault saveDic:mutDic];
                [YLUserDefault saveAppOnBack:NO roomId:-1 socketOnLine:NO];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"videoIsOnHangupNoti" object:nil];
                [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(stopVideoPlayer) object:nil];
                [self performSelector:@selector(stopVideoPlayer) withObject:nil afterDelay:.5f];

            } else if (mid == 30006) {
                //被封号
                if([[YLAudioPlay shareInstance] playTime] > 0) {
                    [[YLAudioPlay shareInstance] callEndPlay];
                }
                [[AgoraManager shareManager] leaveChannel];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"videoIsOnHangupNoti" object:nil];
                [KJJPushHelper deleteAlias];
                [YLUserDefault saveUserDefault:@"0" t_id:@"0" t_is_vip:@"1" t_role:@"0"];
                [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"T_TOKEN"];
                UIWindow *window = [[UIApplication sharedApplication] keyWindow];
                WelcomeViewController *vc = [[WelcomeViewController alloc] init];
                vc.isProhibition = YES;
                window.rootViewController = vc;
                
            }else if(mid == 30007){
                [self getRedPacketCountRequest];
            }else if(mid == 30008){
                //主播连用户
                NSLog(@"___30008:%@",dic);
                if ([dic allKeys].count != 0) {
                    BOOL connect = [YLUserDefault userDefault].connectOnLine;
                    if (connect == YES) {
                        return;
                    }
                    int roomId = [dic[@"roomId"] intValue];

                    UIApplicationState state = [UIApplication sharedApplication].applicationState;
                    BOOL result = (state == UIApplicationStateBackground);
                    
                    _isUserChatLive = NO;
                    
                    NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:dic];
                    [mutDic setObject:[SLHelper getNowTimeTimestamp] forKey:@"nowTime"];
                    [YLUserDefault saveDic:mutDic];
                    
                    [[NSUserDefaults standardUserDefaults] setObject:@"NO" forKey:@"ISJIEDAN"];
                    
                    [self performSelector:@selector(stopVideoPlayer) withObject:nil afterDelay:29.0f];
                    
                    if (!connect) {
                        if (!result) {
                            
                            [YLUserDefault saveConnet:YES];
                            //前端
                            [YLUserDefault saveAppOnBack:NO roomId:roomId socketOnLine:YES];
                            
                            UIViewController *controller = [SLHelper getCurrentVC];
                            //如果当前用户正在观看直播，则要先关闭直播界面，在弹出视频接受页面
                            if ([controller isKindOfClass:[BigLivingUserViewController class]]) {
                                BigLivingUserViewController *bigLivingVC = (BigLivingUserViewController *)controller;
                                
                                [bigLivingVC postDataLogoutRoom];
                                NSLog(@"______bug测试-socket-444444444444444");
                                [self performSelector:@selector(curControllerPresentVC:) withObject:dic afterDelay:1.0];
                            } else {
                                //直接present
                                NSLog(@"______bug测试-socket-5555555555555555");
                                [self curControllerPresentVC:dic];
                            }
                            [[YLAudioPlay shareInstance] callPlay];
                            [[YLAudioPlay shareInstance] startAlertSound];
                            
                        }else{
                            //后台
                            [YLUserDefault saveAppOnBack:YES roomId:roomId socketOnLine:YES];
                            [[YLAudioPlay shareInstance] callPlay];
                            [[YLAudioPlay shareInstance] startAlertSound];
                            [self addlocalNotificationForNewVersion:@"有视频电话"];
                        }
                    }
                }
            } else if (mid == 30010) {
                //余额不足
                [[NSNotificationCenter defaultCenter] postNotificationName:@"liveInsuffiveNoti" object:nil];
            } else if (mid == 30009) {
                //动态红点
                [SLDefaultsHelper saveSLDefaults:@"1" key:@"DynamicNewMsgNumber"];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"DynamicNewMsgNotification" object:nil];
            } else if (mid == 30012) {
                //接通视频的时候下发消息
                NSString *msg = [NSString stringWithFormat:@"%@",dic[@"msgContent"]];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"ChatLivingSystemMsgNotification" object:msg];
                
            } else if (mid == 30013) {
                //主播开启速配的时候下发消息
                NSString *msg = [NSString stringWithFormat:@"%@",dic[@"msgContent"]];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"AnchorMatchingSystemMsgNotification" object:msg];
                
            } else if (mid == 30014) {
                //大房间人数
                NSString *msg = [NSString stringWithFormat:@"%@,|_%@",dic[@"userCount"],dic[@"sendUserName"]];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"BigRoomUserCountNotification" object:msg];
            } else if (mid == 30017) {
                // 公屏推送
                [[FullScreenNotView shareView] showWithAnimationWithParam:dic];
            }else if (mid == 30015) {
                // 收到主播呼过来的语音
                NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:dic];
                [mutDic setObject:[SLHelper getNowTimeTimestamp] forKey:@"nowTime"];
                [YLUserDefault saveDic:mutDic];
                NSString *roomId = [NSString stringWithFormat:@"%@", dic[@"roomId"]];
                NSString *connectUserId = [NSString stringWithFormat:@"%@", dic[@"connectUserId"]];
                [[VoiceManager shareManager] newVoiceComeWithOtherId:[connectUserId integerValue] roomId:[roomId intValue]];
                
//                [self addlocalNotificationForNewVersion:@"有语音电话"];
            }else if (mid == 30016) {
                // 收到用户呼过来的语音
                NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:dic];
                [mutDic setObject:[SLHelper getNowTimeTimestamp] forKey:@"nowTime"];
                [YLUserDefault saveDic:mutDic];
                NSString *roomId = [NSString stringWithFormat:@"%@", dic[@"roomId"]];
                NSString *connectUserId = [NSString stringWithFormat:@"%@", dic[@"connectUserId"]];
                [[VoiceManager shareManager] newVoiceComeWithOtherId:[connectUserId integerValue] roomId:[roomId intValue]];
//                [self addlocalNotificationForNewVersion:@"有语音电话"];
            }else if (mid == 30018) {
                // 收到挂断语音的消息
                NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:[YLUserDefault userDefault].socketdic];
                [mutDic setObject:@"" forKey:@"roomId"];
                [YLUserDefault saveDic:mutDic];
                [YLUserDefault saveAppOnBack:NO roomId:-1 socketOnLine:NO];
                [[VoiceManager shareManager] receiveHangupMessage];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"voiceHangupNot" object:nil];
            }else if (mid == 30019) {
                NSLog(@"___jiedan : 30019：%@", dic);
                int breakUserId = [dic[@"breakUserId"] intValue];
                if (breakUserId == [YLUserDefault userDefault].t_id) {
                    NSLog(@"___jiedan:自己挂断  不推30019");
                    return;
                }
                [[NSNotificationCenter defaultCenter] postNotificationName:@"JIEDANVIDEOOTHERCALLEND_30019" object:nil];
            }else if (mid == 30020) {
                NSLog(@"___jiedan : 30020");
                int breakUserId = [dic[@"breakUserId"] intValue];
                if (breakUserId == [YLUserDefault userDefault].t_id) {
                    return;
                }
                [[NSNotificationCenter defaultCenter] postNotificationName:@"JIEDANVIDEOOTHERCALLEND_30020" object:nil];
            }else if (mid == 30021) {
                //视频警告
                NSString *content = dic[@"content"];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"RECIEVEVIDEOWARNING" object:content];
            } else if (mid == 30022) {
                // 1V2房间 视频 通知连线  用户呼叫主播
                [self mansionNewSocket:dic type:MansionChatTypeVideo];
            } else if (mid == 30023) {
                // 1V2房间 语音 通知连线  用户呼叫主播
                [self mansionNewSocket:dic type:MansionChatTypeVoice];
            } else if (mid == 30024) {
                // 1V2房间语音通知连线  视频挂断
                [self forgetMansionCall:dic];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"MASIONVIDEOHANGUP" object:nil];
            } else if (mid == 30025) {
                // V2房间语音通知连线   语音挂断
                [self forgetMansionCall:dic];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"MASIONVOICEHANGUP" object:nil];
            }
}

// 来电已取消：回前台时 judgeToIsOnVideo 不再弹出。只处理缓存中的同一房间，避免误清新来电
- (void)forgetMansionCall:(NSDictionary *)dic {
    if ([dic[@"roomId"] intValue] == [[YLUserDefault userDefault].socketdic[@"roomId"] intValue]) {
        [YLUserDefault saveAppOnBack:NO roomId:-1 socketOnLine:NO];
    }
}

- (void)mansionNewSocket:(NSDictionary *)dic type:(MansionChatType)type {
    NSLog(@"___ %@", dic);
    if ([dic allKeys].count == 0) {
        return;
    }
    [self performSelector:@selector(stopVideoPlayer) withObject:nil afterDelay:29.0f];
    
    UIApplicationState state = [UIApplication sharedApplication].applicationState;
    BOOL result = (state == UIApplicationStateBackground);
    
    BOOL connect = [YLUserDefault userDefault].connectOnLine;
    
    NSMutableDictionary *mutDic = [NSMutableDictionary dictionaryWithDictionary:dic];
    [mutDic setObject:[SLHelper getNowTimeTimestamp] forKey:@"nowTime"];
    [YLUserDefault saveDic:mutDic];
                    
    if (connect) {
        return;
    }
    if (!result) {
        [YLUserDefault saveConnet:YES];
        //前端
        [YLUserDefault saveAppOnBack:NO roomId:0 socketOnLine:YES];
        
        UIViewController *controller = [SLHelper getCurrentVC];
        //如果当前主播正在速配，则要先关闭速配，在弹出视频接受页面
        if ([controller isKindOfClass:[AnchorMatchingViewController class]]) {
            AnchorMatchingViewController *matchingVC = (AnchorMatchingViewController *)controller;
            //退出速配
            [matchingVC clickedCancelBtn];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self toNewComingVideoViewControllerWithParam:dic type:type];
            });
        }
        //如果当前用户正在观看直播，则要先关闭直播界面，在弹出视频接受页面
        else if ([controller isKindOfClass:[BigLivingUserViewController class]]) {
            BigLivingUserViewController *bigLivingVC = (BigLivingUserViewController *)controller;
            [bigLivingVC postDataLogoutRoom];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self toNewComingVideoViewControllerWithParam:dic type:type];
            });
        }
        else {
            //直接present
            [self toNewComingVideoViewControllerWithParam:dic type:type];
        }
    } else {
        [YLUserDefault saveAppOnBack:YES roomId:0 socketOnLine:YES];
        NSString *tip = @"有府邸视频电话";
        if (type == MansionChatTypeVoice) {
            tip = @"有府邸语音电话";
        }
        [self addlocalNotificationForNewVersion:tip];
    }
}

#pragma mark - mansion
- (void)toNewComingVideoViewControllerWithParam:(NSDictionary *)dic type:(MansionChatType)type{
    [[YLAudioPlay shareInstance] callPlay];
    [[YLAudioPlay shareInstance] startAlertSound];
    [LXTAlertView dismiss:^{
        UIViewController *nowVC = [SLHelper getCurrentVC];
        if ([nowVC isKindOfClass:[MansionVideoViewController class]] || [nowVC isKindOfClass:[MansionCallMeViewController class]]) {
            return;
        }
        MansionVideoViewController *videoVC = [[MansionVideoViewController alloc] init];
        videoVC.isNewComing = YES;
        videoVC.ownerId = [[NSString stringWithFormat:@"%@", dic[@"connectUserId"]] intValue];
        videoVC.mansionRoomId = [[NSString stringWithFormat:@"%@", dic[@"mansionRoomId"]] intValue];
        videoVC.roomId = [[NSString stringWithFormat:@"%@", dic[@"roomId"]] intValue];
        videoVC.chatType = type;
        UINavigationController *navi = [[UINavigationController alloc] initWithRootViewController:videoVC];
        navi.modalPresentationStyle = UIModalPresentationFullScreen;
        [nowVC presentViewController:navi animated:YES completion:nil];
    }];
}

#pragma mark - mansion - -

- (void)getRedPacketCountRequest
{
    dispatch_queue_t queue = dispatch_queue_create("获取未拆开的红包", DISPATCH_QUEUE_CONCURRENT);
    //使用异步函数封装三个任务
    dispatch_async(queue, ^{
        [YLNetworkInterface getRedPacketCount:[YLUserDefault userDefault].t_id block:^(int total) {
            if (total != 0) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"YouHaveNewRedPackageNoti" object:[NSString stringWithFormat:@"%d",total]];
            }
        }];
    });
}

- (void)stopVideoPlayer {
    NSLog(@"___jiedan 30s倒计时  自动关闭声音");
    [[YLAudioPlay shareInstance] callEndNoSoundsPaly];
    [[YLAudioPlay shareInstance] stopDisplayLink];
}

- (void)disconnect
{
    self.generation += 1;
    self.online = NO;
    self.connecting = NO;
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(connectHost) object:nil];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(heartbeat) object:nil];
    [[YLZegoSession shared] stopCapabilityReports];
    [self.task cancel];
    self.task = nil;
}

- (void)curControllerPresentVC:(NSDictionary *)dic {
    [LXTAlertView dismiss:^{
        UIViewController *controller = [SLHelper getCurrentVC];
        if (self.isUserChatLive) {
            //弹出主播接听窗口
            NSLog(@"______bug测试-弹出主播界面 收到socket：%@", dic);
            AnchorChatLivingViewController *vc = [[AnchorChatLivingViewController alloc] init];
            vc.roomId   = [dic[@"roomId"] intValue];
            vc.userId = [dic[@"connectUserId"] intValue];
            vc.isMeCallOther = NO;
            [[YLZegoSession shared] resolveRoom:vc.roomId peerId:vc.userId chatType:[dic[@"chatType"] intValue] ?: 1 done:nil];
            UINavigationController *navi = [[UINavigationController alloc] initWithRootViewController:vc];
            navi.modalPresentationStyle = UIModalPresentationFullScreen;
            [controller presentViewController:navi animated:YES completion:nil];
            
        } else {
            //弹出用户接听窗口
            NSLog(@"______bug测试-弹出用户界面 收到socket：%@", dic);
            UserChatLivingViewController *vc = [[UserChatLivingViewController alloc] init];
            vc.roomId   = [dic[@"roomId"] intValue];
            vc.anthorId = [dic[@"connectUserId"] intValue];
            vc.isMeCallOther = NO;
            [[YLZegoSession shared] resolveRoom:vc.roomId peerId:vc.anthorId chatType:[dic[@"chatType"] intValue] ?: 1 done:nil];
            UINavigationController *navi = [[UINavigationController alloc] initWithRootViewController:vc];
            navi.modalPresentationStyle = UIModalPresentationFullScreen;
            [controller presentViewController:navi animated:YES completion:nil];
        }
    }];
}

- (void)sendMessage:(NSDictionary *)dic {
    NSInteger otherId = [dic[@"activeUserId"] integerValue];
    
    NSString *identifier = [NSString stringWithFormat:@"%ld",otherId+10000];
    //创建聊天
    if ([YLZegoIM shared].loggedIn) {
        [[YLZegoIM shared] sendText:[NSString stringWithFormat:@"%@", dic[@"msgContent"] ?: @""] toPeerUserId:otherId done:^(BOOL ok, NSString *message) {
        }];
        return;
    }
    TIMConversation *c2cConversation = [[TIMManager sharedInstance] getConversation:TIM_C2C receiver:identifier];
    //发送消息
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:dic[@"msgContent"]];
    
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:textElem];
    
    [c2cConversation sendMessage:msg succ:nil fail:nil];
    
}


- (void)addlocalNotificationForNewVersion:(NSString *)title {
    if (@available(iOS 10.0, *)) {
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = title;
        content.body = @"赶快去接听吧";
        content.badge = @1;
        content.sound = [UNNotificationSound defaultSound];
        
        UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
        
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"XMSWNotification" content:content trigger:trigger];
        
        [center addNotificationRequest:request withCompletionHandler:^(NSError *_Nullable error) {
            
        }];
        
    }
    
}

- (void)URLSession:(NSURLSession *)session webSocketTask:(NSURLSessionWebSocketTask *)webSocketTask didOpenWithProtocol:(NSString *)protocol {
    NSLog(@"wss opened protocol=%@", protocol);
    if (webSocketTask != self.task) {
        return;
    }
    NSString *token = [[NSUserDefaults standardUserDefaults] objectForKey:@"T_TOKEN"];
    NSDictionary *login = @{@"mid": @30001,
                            @"userId": @([YLUserDefault userDefault].t_id),
                            @"t_token": token ?: @""};
    NSData *data = [NSJSONSerialization dataWithJSONObject:login options:0 error:nil];
    NSString *json = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    [self sendText:json];
}

- (void)URLSession:(NSURLSession *)session webSocketTask:(NSURLSessionWebSocketTask *)webSocketTask didCloseWithCode:(NSURLSessionWebSocketCloseCode)closeCode reason:(NSData *)reason {
    NSString *text = reason ? [[NSString alloc] initWithData:reason encoding:NSUTF8StringEncoding] : @"";
    NSLog(@"wss close code=%ld reason=%@", (long)closeCode, text);
    if (closeCode == NSURLSessionWebSocketCloseCodePolicyViolation) {
        self.generation += 1;
        self.online = NO;
        self.connecting = NO;
    }
}

- (BOOL)isConnected {
    return self.online;
}

@end

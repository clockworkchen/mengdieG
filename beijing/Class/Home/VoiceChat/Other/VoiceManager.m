//
//  VoiceManager.m
//  beijing
//
//  Created by 黎 涛 on 2019/9/20.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "VoiceManager.h"
#import "VoiceViewController.h"
#import "YLNetworkInterface.h"
#import "YLAudioPlay.h"
#import "YLValidExtension.h"
#import "LXTAlertView.h"
#import "YLInsufficientManager.h"
#import "videochatInsuffiView.h"
#import "YLTapGesture.h"
#import "JChatConstants.h"
#import "DefineConstants.h"
#import "YLRechargeVipController.h"
#import "BigLivingUserViewController.h"
#import "YLSocketExtension.h"
#import "VIPRechargeViewController.h"

// iOS10注册APNs所需头文件
#ifdef NSFoundationVersionNumber_iOS_9_x_Max
#import <UserNotifications/UserNotifications.h>
#endif

@implementation VoiceManager

#pragma mark - init
+ (instancetype)shareManager {
    static VoiceManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[VoiceManager alloc] init];
    });
    return manager;
}

#pragma mark - present voice vc
- (void)getUserInfo {
    
    //lsl update start
    [YLNetworkInterface getUserInfoByIdUser:_otherId block:^(personalCenterHandle *handle) {
        NSDictionary *dic = [handle mj_keyValues];
        [self presentedVoiceVCWithUserInfo:dic];
    }];
    //lsl update end

    
}

- (void)presentedVoiceVCWithUserInfo:(NSDictionary *)userInfo {
    if (_voiceType == VoiceTypeNewVoice) {
        [[YLAudioPlay shareInstance] callPlay];
        [[YLAudioPlay shareInstance] startAlertSound];
    }
    UIViewController *curVC = [SLHelper getCurrentVC];
    VoiceViewController *voiceVC = [[VoiceViewController alloc] init];
    voiceVC.userInfo = userInfo;
    voiceVC.otherId = _otherId;
    voiceVC.voiceType = _voiceType;
    voiceVC.roomId = _roomId;
    voiceVC.isJiedan = _isJiedan;
    voiceVC.chatType = _chatType;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:voiceVC];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;

    [curVC presentViewController:nav animated:YES completion:nil];
}

#pragma mark - 呼叫他人
- (void)callOtherWithOtherId:(NSInteger)otherId isJiedan:(BOOL)isJiedan chatType:(int)chatType {
    
    // 检测麦克风权限
    BOOL isOpenMicro = [YLValidExtension judgeMicrophone];
    if (isOpenMicro == NO) {
        [LXTAlertView alertViewWithTitle:@"提示" message:@"此App会在视频聊天服务中访问您的麦克风权限" cancleTitle:@"取消" sureTitle:@"去开启" sureHandle:^{
            NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
                [[UIApplication sharedApplication] openURL:settingsURL];
            }
        }];
        return;
    }
    
    if (![[YLSocketExtension shareInstance] isConnected]) {
        [SVProgressHUD showInfoWithStatus:@"当前连接已断开，请重试"];
        [[YLSocketExtension shareInstance] disconnect];
        [[YLSocketExtension shareInstance] connectHost];
        return;
    }
    
    if (otherId == [YLUserDefault userDefault].t_id) {
        [SVProgressHUD showInfoWithStatus:@"不能和自己语音通话"];
        return;
    }
    
    if ([YLUserDefault userDefault].t_sex == 1 && [YLUserDefault userDefault].t_is_svip == 0) {
        [YLNetworkInterface svipSwitchWithAnchorId:(int)otherId Success:^(int resultCode, NSString *message) {
            if (resultCode == 1) {
                [self callWithOtherId:otherId isJiedan:isJiedan chatType:chatType];
            } else if (resultCode == 2){
                [LXTAlertView alertViewDefaultWithTitle:@"提示" message:message sureHandle:^{
                    [self callWithOtherId:otherId isJiedan:isJiedan chatType:chatType];
                }];
            } else {
                [SVProgressHUD showInfoWithStatus:message];
            }
        }];
    } else {
        [self callWithOtherId:otherId isJiedan:isJiedan chatType:chatType];
    }
}

- (void)callWithOtherId:(NSInteger)otherId isJiedan:(BOOL)isJiedan chatType:(int)chatType {
    
    _isJiedan = isJiedan;
    _chatType = chatType;
    
    _otherId = otherId;
    _voiceType = VoiceTypeCallOther;
    
    BOOL isUser = YES;
    if ([YLUserDefault userDefault].t_role == 1) {
        isUser = NO;
    }
    
    if (isUser) {
        //用户呼叫主播
        _userId  = [YLUserDefault userDefault].t_id;
        _anchorId = otherId;
    } else {
        //主播呼叫用户
        _userId  = otherId;
        _anchorId = [YLUserDefault userDefault].t_id;
    }
    
    _isUser  = isUser;
    
    [SVProgressHUD show];
    [YLNetworkInterface getVideoChatAutograph:(int)_userId anchorId:(int)_anchorId chatType:2 block:^(NSString *userSig, int roomId, int onlineState) {
        self.roomId = roomId;
        self.userSig= userSig;
        if (onlineState == 1 && isUser) {
            //不足一分钟，提醒充值
            [SVProgressHUD dismiss];
            [self showRechargeView];
        } else if (onlineState == -1 && isUser) {
            //余额不足，提醒充值
            [SVProgressHUD dismiss];
            [[YLInsufficientManager shareInstance] insufficientShow];
        } else {
            //发起呼叫
            [self startChatLive];
        }
    }];
}

- (void)startChatLive {
    if (_isUser) {
        //用户对主播
        [YLNetworkInterface launchVideoUserId:(int)_userId coverLinkUserId:(int)_anchorId roomId:_roomId chatType:self.chatType block:^(int code) {
            if (code == 1) {
                if (self.roomId > 0) {
                    [YLUserDefault saveConnet:YES];
                    [self getUserInfo];
                }
            } else {
                if (code == -4) {
                    //余额不足
                    [SVProgressHUD dismiss];
                    [[YLInsufficientManager shareInstance] insufficientShow];
                }
            }
        }];
    } else {
        //主播对用户
        [YLNetworkInterface anchorLaunchVideoChat:(int)_anchorId userId:(int)_userId roomId:_roomId chatType:self.chatType block:^(int code) {
            if (code == 1) {
                [self getUserInfo];
            }
        }];
    }
}

- (void)showRechargeView {
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    bgView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.3];
    bgView.tag = 100;
    [[UIApplication sharedApplication].keyWindow addSubview:bgView];
    
    NSArray *xibArray = [[NSBundle mainBundle]loadNibNamed:@"videochatInsuffiView" owner:nil options:nil];
    videochatInsuffiView *suffiView = xibArray[0];
    [suffiView suffiCordius];
    [bgView addSubview:suffiView];
    
    [YLTapGesture addTaget:self sel:@selector(closeSuffiView) view:suffiView.closeBtn];
    //充值
    [YLTapGesture addTaget:self sel:@selector(inputRechargeVC) view:suffiView.rechargeBtn];
    //是否继续呼叫
    [YLTapGesture addTaget:self sel:@selector(judgeCalling) view:suffiView.callingNowBtn];
    
    [suffiView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(SCREEN_WIDTH/2. - 310/2.);
        make.top.mas_equalTo(SCREEN_HEIGHT/2. - 149/2.);
        make.width.mas_equalTo(310);
        make.height.mas_equalTo(149);
    }];
}

- (void)inputRechargeVC {
    [self closeSuffiView];
    
    UIViewController *curController = [SLHelper getCurrentVC];
    
    YLRechargeVipController *vipVC = [YLRechargeVipController new];
    [curController.navigationController pushViewController:vipVC animated:NO];
}

- (void)closeSuffiView {
    for (UIView *view in [UIApplication sharedApplication].keyWindow.subviews) {
        if (view.tag == 100) {
            [view removeFromSuperview];
        }
    }
}

- (void)judgeCalling {
    _isUser = YES;
    [self startChatLive];
    
    [self closeSuffiView];
}



#pragma mark - 新语音来电
- (void)newVoiceComeWithOtherId:(NSInteger)otherId roomId:(int)roomId {
    _otherId = otherId;
    _voiceType = VoiceTypeNewVoice;
    _roomId = roomId;
    _isJiedan = NO;
    
    [self checkNowStatus];

    [self performSelector:@selector(stopVideoPlayer) withObject:nil afterDelay:29.0f];
}

- (void)checkNowStatus {
    //检测当前 的状态
    UIApplicationState state = [UIApplication sharedApplication].applicationState;
    BOOL result = (state == UIApplicationStateBackground);
    BOOL connect = [YLUserDefault userDefault].connectOnLine;
    if (!connect) {
        if (!result) {
            [YLUserDefault saveConnet:YES];
            //前端
            [YLUserDefault saveAppOnBack:NO roomId:_roomId socketOnLine:YES];
            
            UIViewController *controller = [SLHelper getCurrentVC];
            //如果当前用户正在观看直播，则要先关闭直播界面，在弹出视频接受页面
            if ([controller isKindOfClass:[BigLivingUserViewController class]]) {
                BigLivingUserViewController *bigLivingVC = (BigLivingUserViewController *)controller;
                
                [bigLivingVC postDataLogoutRoom];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self getUserInfo];
                });
            } else {
                [self getUserInfo];
            }
            
        }else{
            //后台
            [YLUserDefault saveAppOnBack:YES roomId:_roomId socketOnLine:YES];
            [self addlocalNotificationForNewVersion:@"有语音电话"];
        }
    }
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

#pragma mark - 挂断
- (void)hangupVoiceWithOtherId:(NSInteger)otherId {
    _otherId = otherId;
    // 用户主动挂断
    [self stopVideoPlayer];
    
    [YLUserDefault saveConnet:NO];
    [YLUserDefault saveAppOnBack:NO roomId:_roomId socketOnLine:NO];
    [YLNetworkInterface breakLinkRoomId:_roomId];
    [[AgoraManager shareManager] leaveChannel];
}

- (void)receiveHangupMessage {
    // 收到对方的挂断消息
    
    [YLUserDefault saveConnet:NO];
    [YLUserDefault saveAppOnBack:NO roomId:_roomId socketOnLine:NO];
    [[AgoraManager shareManager] leaveChannel];
    [self stopVideoPlayer];
}

#pragma mark - func
- (void)stopVideoPlayer {
    [[YLAudioPlay shareInstance] callEndNoSoundsPaly];
    [[YLAudioPlay shareInstance] stopDisplayLink];
}



@end

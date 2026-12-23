//
//  AnchorChatLivingViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/2/27.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "AnchorChatLivingViewController.h"
#import "ChatLiveMeCallOtherView.h"
#import "ChatLiveOtherCallMeView.h"
#import "AnchorMatchingLivingTempView.h"
#import "YLTapGesture.h"
#import "UIAlertCon+Extension.h"
#import "YLValidExtension.h"
#import "ZYGiftRedEnvep.h"
#import "YLJsonExtension.h"
#import "GiftModel.h"
#import "YLBrushGigft.h"
#import "YLAudioPlay.h"
#import "UserMatchingLivingView.h"
#import "SVGAParser.h"
#import "SVGAPlayer.h"
#import "NewMessageAlertView.h"
#import "SensitiveWordTools.h"

#import "VideoWarningAlertView.h"
#import "YLUploadImageExtension.h"
#import "BanRecordingManager.h"
#import "LXTAlertView.h"
#import "APIManager.h"

#import "AgoraManager.h"
#import "FUCameraManager.h"
#import "YLZegoSession.h"
#import "YLZegoRTC.h"

#import "PulpShadeView.h"

@interface AnchorChatLivingViewController ()

<
SVGAPlayerDelegate,
AgoraRtcEngineDelegate
>

//呼叫视图
@property (nonatomic, strong) ChatLiveMeCallOtherView   *chatLiveMeCallOtherView;
//被呼叫视图
@property (nonatomic, strong) ChatLiveOtherCallMeView   *chatLiveOtherCallMeView;
//对方关闭了摄像头
@property (nonatomic, strong) AnchorMatchingLivingTempView *livingTempView;
//主播数据
@property (nonatomic, strong) PersonalDataHandle        *personalHandle;
//主窗口
@property (nonatomic, strong) UIImageView   *windowBigImageView;
//接通视频试图
@property (nonatomic, strong) UserMatchingLivingView    *liveView;
//计时器
@property (nonatomic, strong) dispatch_source_t matchTimer;
//切换大小画面标识
@property (nonatomic, assign) BOOL          isChangedViewTemp;
//是否连接成功
@property (nonatomic, assign) BOOL          isChatLived;

/** 视频时聊天信息 */
@property (nonatomic, strong) TIMConversation *c2cConversation;
/** 收到的上一条消息 */
@property (nonatomic, strong) TIMMessage      *lastMessage;

//礼物特效
@property (nonatomic, strong) SVGAParser    *parser;
@property (nonatomic, strong) SVGAPlayer    *player;

//tiLive
@property (nonatomic, strong) UIImageView    *locationVideoImageView;

@property (nonatomic, strong) UIImageView *otherImageView;
@property (nonatomic, strong) UIImageView *selfHeadImageV;
@property (nonatomic, strong) UIImageView *cycleImageView;

//截图鉴黄
@property (nonatomic, assign) BOOL t_screenshot_anchor_switch;
@property (nonatomic, strong) NSMutableArray *t_screenshot_time_list;
@property (nonatomic, assign) NSInteger totleCount;
@property (nonatomic, strong) UILabel *yellowTipLabel;
@property (nonatomic, assign) NSInteger animationCount;
@property (nonatomic, copy) NSString *tipContent;

@property (nonatomic, strong) UIView *selfView; //用于添加自己视图的蒙版
@property (nonatomic, strong) PulpShadeView *selfShade;
@property (nonatomic, strong) PulpShadeView *otherShade;


@property (nonatomic, strong) FUCameraManager *cameraManager;
@property (nonatomic, assign) BOOL endingCall;

// 关闭用户视图
@property (nonatomic, strong) UIImageView *closeUserShade;
@property (nonatomic, strong) UIView *userView;//用于添加用用户视图的蒙版



@end

@implementation AnchorChatLivingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = UIColor.blackColor;
    
    //截图鉴黄  请求是否需要截图鉴黄开关和时间
    self.t_screenshot_time_list = [NSMutableArray array];
    self.totleCount = 0;
    [YLNetworkInterface getVideoScreenshotStatusSuccess:^(NSDictionary *dataDic) {
        self.t_screenshot_anchor_switch = [dataDic[@"t_screenshot_anchor_switch"] boolValue];
        self.t_screenshot_time_list = [NSMutableArray arrayWithArray:dataDic[@"t_screenshot_time_list"]];
        self.totleCount = self.t_screenshot_time_list.count;
        if (![[NSString stringWithFormat:@"%@", dataDic[@"t_screenshot_video_content"]] containsString:@"null"]) {
            self.tipContent = [NSString stringWithFormat:@"%@", dataDic[@"t_screenshot_video_content"]];
        }
    }];
    
       
    [self initWithVideoWindow];
    
    //金币耗尽，系统挂断
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(clickedLivingViewEndBtn) name:@"videoIsOnHangupNoti" object:nil];
    //键盘通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardHide:) name:UIKeyboardWillHideNotification object:nil];
    //视频接通后的系统消息通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(addSystemMsg:) name:@"ChatLivingSystemMsgNotification" object:nil];
    //收到新消息的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(warningAlert:) name:@"RECIEVEVIDEOWARNING" object:nil];
    
    self.animationCount = MAXFLOAT;
    
}

- (void)warningAlert:(NSNotification *)not {
    NSString *content = (NSString *)not.object;
    VideoWarningAlertView *alert = [[VideoWarningAlertView alloc] init];
    [alert showWithContent:content];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
    
    
    [[NewMessageAlertView shareView] stopAnimation];
    
    // 开启屏幕常亮
    [UIApplication sharedApplication].idleTimerDisabled = YES;
    [[BanRecordingManager shareManager] addBanScreenRecordingNotification];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[ZYGiftRedEnvep shareInstance] hideBlackMaskView];
    [[BanRecordingManager shareManager]removeBanScreenRecordingNotification];
}


#pragma mark -- UI
- (void)setupUI {
    self.view.backgroundColor = [UIColor blackColor];
    
    if (_isMeCallOther) {
        //呼叫
        [self.view addSubview:self.chatLiveMeCallOtherView];
        _chatLiveMeCallOtherView.isUser = NO;
    } else {
        //被呼叫
        [self.view addSubview:self.chatLiveOtherCallMeView];
        _chatLiveOtherCallMeView.isUser = NO;
    }
    
    [self getDataWithAnthor];
    
    //添加事件
//    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewSwitchBtn) view:_chatLiveMeCallOtherView.switchBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewEndBtn) view:_chatLiveMeCallOtherView.endBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewEndBtn) view:_chatLiveOtherCallMeView.endBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewChatBtn) view:_chatLiveOtherCallMeView.chatBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewSwitchBtn) view:self.liveView.userMatchingLivingActionView.switchBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedFollowBtn) view:_liveView.anchorMatchingLivingPersonView.followBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewChangeBtn) view:_liveView.userMatchingLivingActionView.changeBtn];
    [YLTapGesture addTaget:self sel:@selector(endButtonClick:) view:_liveView.userMatchingLivingActionView.endBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewGiftBtn) view:_liveView.userMatchingLivingActionView.giftBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewVoiceBtn) view:_liveView.userMatchingLivingActionView.voiceBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewMsgBtn) view:_liveView.userMatchingLivingActionView.msgBtn];
    [YLTapGesture tapGestureTarget:self sel:@selector(clickedLivingViewSmallBlackView) view:_liveView.smallRightTopVideoBlackView];
    
}


- (void)initWithVideoWindow {
    
    
    if (_isMeCallOther) {
        [self startMatchingGCDTimerIsFirst:YES];
        
        [self.view addSubview:self.windowBigImageView];
        
        [self joinChannel];
    }
    
    [self setupUI];
    
}

- (void)addSystemMsg:(NSNotification *)notification {
    NSString *strMsg  = notification.object;
    [_liveView chatLivingMsgListData:strMsg isSelf:NO isSystemMsg:YES];
}

- (void)clickedFollowBtn {
    if (_liveView.personHandle.isFollow == 0) {
        [self postDataWithFollow];
    } else {
        [self postDataWithFollowed];
    }
}

- (void)postDataWithFollow {
    [SVProgressHUD showWithStatus:@"关注中..."];
    WEAKSELF
    [YLNetworkInterface addAttention:[YLUserDefault userDefault].t_id coverFollowUserId:_userId block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.liveView.personHandle.isFollow = 1;
            [weakSelf.liveView.anchorMatchingLivingPersonView.followBtn setTitle:@"已关注" forState:UIControlStateNormal];
        }
    }];
}

- (void)postDataWithFollowed {

    WEAKSELF
    [YLNetworkInterface cancelAtttention:[YLUserDefault userDefault].t_id coverFollowUserId:_userId  block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.liveView.personHandle.isFollow = 0;
            [weakSelf.liveView.anchorMatchingLivingPersonView.followBtn setTitle:@"关注" forState:UIControlStateNormal];
        }
    }];
}

#pragma mark -- Net
- (void)getDataWithAnthor {
    

    WEAKSELF
    //lsl update start
    [YLNetworkInterface getUserInfoByIdUser:_userId block:^(personalCenterHandle *handle) {
        PersonalDataHandle *dataHandle = [PersonalDataHandle new];
        
        dataHandle.t_nickName = handle.nickName;
        dataHandle.t_handImg = handle.handImg;
        dataHandle.t_cover_img = handle.t_cover_img;
        dataHandle.goldLevel = (int)handle.goldLevel;
        dataHandle.t_city = handle.t_city;
        dataHandle.balance = handle.balance;
        dataHandle.isFollow = handle.isFollow;
        
        weakSelf.personalHandle = dataHandle;
        
        if (weakSelf.isMeCallOther) {
            [weakSelf.chatLiveMeCallOtherView.chatLivePersonInfoView initWithData:weakSelf.personalHandle];
        } else {
            [weakSelf.chatLiveOtherCallMeView.chatLivePersonInfoView initWithData:weakSelf.personalHandle];
            weakSelf.chatLiveOtherCallMeView.tempLb.text = [NSString stringWithFormat:@"%@邀请您进行视频通话...",weakSelf.personalHandle.t_nickName];
            
            if (weakSelf.personalHandle.coverList.count > 0) {

                [weakSelf.chatLiveOtherCallMeView.coverImageView sd_setImageWithURL:[NSURL URLWithString:weakSelf.personalHandle.t_cover_img]];
            }
            
        }
    }];
    //lsl update end
    
}


- (void)sendIMText:(NSString *)text {
    NSString *sendText = text;
    //判断输入的内容是否含有敏感词
    BOOL hasSensitive = [[SensitiveWordTools sharedInstance] hasSensitiveWord:text];
    if (hasSensitive) {
        sendText = [[SensitiveWordTools sharedInstance] filter:text];
    }
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:sendText];
    
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:textElem];
    
    [self.c2cConversation sendMessage:msg succ:^(){
        
        [self updateMessage:msg];
        
    }fail:^(int code, NSString * err) {
        NSString *error = [NSString stringWithFormat:@"出错了->code:%d,msg:%@",code,err];
        [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:error alertControllerSheetActionTitles:nil alertControllerSureActionTitle:nil alertControllerCancelActionTitle:@"知道了" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:nil alertControllerAlertCancelActionBlock:nil];
    }];
    
}

- (void)updateMessage:(TIMMessage *)msg {
    
    //上报已读
    [self.c2cConversation setReadMessage:nil succ:nil fail:nil];
    
    if ([msg isEqual:_lastMessage]) {
        return;
    }
    
    _lastMessage = msg;
    
    
    int cnt = [msg elemCount];
    for (int i = 0; i < cnt; i++) {
        TIMElem *elem = [msg getElem:i];
        
        //文字消息
        if ([elem isKindOfClass:[TIMTextElem class]]) {
            TIMTextElem *textElem = (TIMTextElem *)elem;
            if (msg.isSelf) {
                NSString *msg = [NSString stringWithFormat:@"我：%@",textElem.text];
                [_liveView chatLivingMsgListData:msg isSelf:YES isSystemMsg:NO];
                
            } else {
                [_liveView chatLivingMsgListData:textElem.text isSelf:NO isSystemMsg:NO];
            }
        }
        
    }
    
}

#pragma mark -- Action
- (void)clickedLivingViewSwitchBtn {
    self.liveView.userMatchingLivingActionView.switchBtn.selected = !self.liveView.userMatchingLivingActionView.switchBtn.selected;
    [self checkIsNeedCloseUserView];
}

- (void)checkIsNeedCloseUserView {
    [self.closeUserShade removeFromSuperview];
    if (self.liveView.userMatchingLivingActionView.switchBtn.selected) {
        self.closeUserShade = [[UIImageView alloc] initWithFrame:self.userView.bounds];
        self.closeUserShade.image = [UIImage imageNamed:@"shadeView"];
        [self.userView addSubview:self.closeUserShade];
    }
}

- (void)endButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    [LXTAlertView alertViewWithTitle:@"" message:@"你确定退出聊天吗？" cancleTitle:@"狠心挂断" sureTitle:@"再聊一会" sureHandle:^{
        
    } cancleHandle:^{
        [self clickedLivingViewEndBtn];
    }];
}

- (void)clickedLivingViewEndBtn {
    if (self.endingCall) {
        return;
    }
    self.endingCall = YES;
    [LXTAlertView dismiss:^{
        [[NSNotificationCenter defaultCenter] removeObserver:self];
        
        
        if (self.matchTimer) {
            dispatch_source_cancel(self.matchTimer);
        }
        
        [[YLAudioPlay shareInstance] callEndPlay];
        [[YLAudioPlay shareInstance] stopDisplayLink];
        [YLUserDefault saveConnet:NO];
        [YLUserDefault saveAppOnBack:NO roomId:self.roomId socketOnLine:NO];
        [YLNetworkInterface breakLinkRoomId:self.roomId];
        
        if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
            [[YLZegoRTC shared] leaveRoom];
        } else {
            [self.cameraManager stopCapture];
            [[AgoraManager shareManager] leaveChannel];
        }
        
        
        // 关闭屏幕常亮
        [UIApplication sharedApplication].idleTimerDisabled = NO;
        if (self.isChatLived) {
            [self dismissViewControllerAnimated:YES completion:^{
                [[NSNotificationCenter defaultCenter] postNotificationName:@"inputStarRateVCNoti" object:nil];
            }];
        } else {
            [self dismissViewControllerAnimated:YES completion:^{
            }];
        }
    }];
}

- (void)clickedLivingViewChatBtn {
    __weak typeof(self) weakSelf = self;
    [[YLZegoSession shared] resolveRoom:self.roomId peerId:self.userId chatType:1 done:^(BOOL resolved, BOOL zego) {
        if (!resolved) {
            [SVProgressHUD showInfoWithStatus:@"通话状态获取失败"];
            return;
        }
        if (!zego) {
            [weakSelf joinChannel];
            return;
        }
        [YLNetworkInterface videoCharBeginTimingAnthorId:[YLUserDefault userDefault].t_id userId:weakSelf.userId roomId:weakSelf.roomId chatType:1 block:^(int code) {
            NSLog(@"anchor beginTiming code=%d room=%d", code, weakSelf.roomId);
            if (code == 1) {
                [weakSelf joinChannel];
            } else if (code == -1) {
                [SVProgressHUD showInfoWithStatus:@"对方余额不足"];
                [weakSelf clickedLivingViewEndBtn];
            } else {
                [SVProgressHUD showInfoWithStatus:@"接听失败"];
                [weakSelf clickedLivingViewEndBtn];
            }
        }];
    }];
}

- (void)clickedLivingViewChangeBtn {
    [self.cameraManager switchCamera];
    
}

- (void)clickedLivingViewVoiceBtn {
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        [[YLZegoRTC shared] muteLocalAudio:!_liveView.userMatchingLivingActionView.voiceBtn.selected];
    } else {
        [[AgoraManager shareManager] muteLocalAudioStream:!_liveView.userMatchingLivingActionView.voiceBtn.selected];
    }
    _liveView.userMatchingLivingActionView.voiceBtn.selected = !_liveView.userMatchingLivingActionView.voiceBtn.selected;
    
}

- (void)clickedLivingViewVoiceBtn:(UIButton *)sender {
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        [[YLZegoRTC shared] muteLocalAudio:!sender.selected];
    } else {
        [[AgoraManager shareManager] muteLocalAudioStream:!sender.selected];
    }
    sender.selected = !sender.selected;
}

- (void)clickedLivingViewMsgBtn {
    [_liveView.chatLivingTextView.textView becomeFirstResponder];
}

- (void)clickedLivingViewGiftBtn {
    UIImage *headImage = [UIImage imageNamed:@"default"];
    
    [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_userId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
        if (isSuccess) {
            NSDictionary *dic = @{};
            if ([name isEqualToString:@"[红包]"]) {
                dic = @{@"type":@"0",@"gold_number":[NSNumber numberWithInt:coins]};
                
                [self brushGift:headImage giftImage:[UIImage imageNamed:@"gift_coin"] name:@"我" giftName:[NSString stringWithFormat:@"%d个【金币】",coins] userId:[NSString stringWithFormat:@"%d",giftId]];
            }else{
                dic = @{@"type":@"1",@"gift_id":[NSNumber numberWithInt:giftId],@"gift_name":name,@"gift_still_url":giftUrl,@"gift_gif_url":gifUrl,@"gold_number":[NSNumber numberWithInt:coins]};
                
                UIImageView *giftImageView = [UIImageView new];
                [giftImageView sd_setImageWithURL:[NSURL URLWithString:giftUrl] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    
                    [self brushGift:headImage giftImage:image name:@"我" giftName:[NSString stringWithFormat:@"1个%@",name] userId:[NSString stringWithFormat:@"%d",giftId]];
                    
                    [giftImageView removeFromSuperview];
                }];
                
                [self playGiftAnimation:gifUrl];
            }
        }
    }];
}

- (void)playGiftAnimation:(NSString *)gifUrl {
    [self.parser parseWithURL:[NSURL URLWithString:gifUrl] completionBlock:^(SVGAVideoEntity * _Nullable videoItem) {
        if (videoItem != nil) {
            self.player.videoItem = videoItem;
            [self.player startAnimation];
        }
    } failureBlock:nil];
}

- (void)clickedLivingViewSmallBlackView {
    //切换画面
    if (!_isChangedViewTemp) {
        //切换为主播大图，用户小图
        self.locationVideoImageView = _liveView.fullVideoImageView;
        self.selfView = _liveView.fullVideoBlackView;
        self.userView = _liveView.smallRightTopVideoBlackView;
        [self.cameraManager setLocalView:_locationVideoImageView];
        [[AgoraManager shareManager] setRemoteViewWithId:self.userId view:_liveView.smallRightTopVideoImageView];
    } else {
        //切换为用户大图，主播小图
        self.locationVideoImageView = _liveView.smallRightTopVideoImageView;
        self.selfView = _liveView.smallRightTopVideoBlackView;
        self.userView = _liveView.fullVideoBlackView;
        [self.cameraManager setLocalView:_locationVideoImageView];
        [[AgoraManager shareManager] setRemoteViewWithId:self.userId view:_liveView.fullVideoImageView];
    }
    [self checkIsNeedCloseUserView];
    _isChangedViewTemp = !_isChangedViewTemp;
    [self reSetMyPulpViewFrame];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
    _liveView.msgListVC.view.hidden = !_liveView.msgListVC.view.hidden;
}

- (void)startMatchingGCDTimerIsFirst:(BOOL)isFirst {
    //倒计时30s，没人接听就挂断
//    if (isFirst == YES) {
//        [[YLAudioPlay shareInstance] callPlay];
//    }
    WEAKSELF
    __block NSInteger count = 30;
    dispatch_queue_t queue  = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            
            if (count >= 1) {
                count --;
            } else {
                [SVProgressHUD showInfoWithStatus:@"对方无应答,连接已挂断"];
                [weakSelf clickedLivingViewEndBtn];
            }
        });
        
    });
    dispatch_resume(_matchTimer);
}

- (void)startGCDTimer {
    WEAKSELF
    __block NSInteger timeCount = 0;
    [[YLZegoSession shared] startClock:(int)self.roomId];
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            timeCount++;
            // timeCount only drives polling and screenshots; the displayed time follows the calibrated clock
            NSInteger elapsed = [[YLZegoSession shared] elapsedForRoom:self.roomId];
            NSString *time = [NSString stringWithFormat:@"%ld", (long)(elapsed >= 0 ? elapsed : timeCount)];
            weakSelf.liveView.userMatchingLivingActionView.timeLb.text = [SLHelper getHHMMSSFromSS:time];
            
            [self pulpTimeCountDown];
            
            //轮询
            if (timeCount > 1 && timeCount%30 == 0) {
                [self requestVideoState];
                [[YLZegoSession shared] syncClock:self.roomId];
            }
            
            //鉴黄截图
            if (self.t_screenshot_anchor_switch == 1 && self.t_screenshot_time_list.count > 0 && timeCount > 0) {
                //只有开关是1并且填写了截图时间间隔的才需要截图鉴黄
                if (self.totleCount == 1) {
                    NSInteger listTime = [self.t_screenshot_time_list[0] integerValue];
                    if (timeCount == listTime-10) {
                        [self showTipAnimationWithCount:timeCount];
                    }
                    if (timeCount%listTime == 0) {
                        [self screenShot];
                    }
                } else {
                    NSString *arrCountStr = self.t_screenshot_time_list[0];
                    NSInteger arrCount = [arrCountStr integerValue];
                    if (timeCount == arrCount-10) {
                        [self showTipAnimationWithCount:timeCount];
                    }
                    if (arrCount == timeCount && time > 0) {
                        [self screenShot];
                        if ([self.t_screenshot_time_list containsObject:arrCountStr]) {
                            [self.t_screenshot_time_list removeObject:arrCountStr];
                        }
                    }
                }
            }
            if (timeCount == self.animationCount+15) {
                [self removeTipAnimation];
            }
        });
    });
    dispatch_resume(_matchTimer);
}

- (void)showTipAnimationWithCount:(NSInteger)count {
    self.yellowTipLabel.text = self.tipContent;
    self.animationCount = count;
    self.yellowTipLabel.x = App_Frame_Width;
    [UIView animateWithDuration:1 animations:^{
        self.yellowTipLabel.x = 30;
    }];
}

- (void)removeTipAnimation {
    if (!_yellowTipLabel) return;
    [UIView animateWithDuration:1 animations:^{
        self.yellowTipLabel.x = -self.yellowTipLabel.width;
    }];
}

- (UILabel *)yellowTipLabel {
    if (!_yellowTipLabel) {
        NSString *text = @"注意注意注意 十秒后要鉴黄截图 请规范视频";
        _yellowTipLabel = [UIManager initWithLabel:CGRectMake(App_Frame_Width, SafeAreaTopHeight-44+200, App_Frame_Width-60, 90) text:text font:16 textColor:UIColor.redColor];
        _yellowTipLabel.numberOfLines = 3;
        [self.view addSubview:_yellowTipLabel];
    }
    return _yellowTipLabel;
}

- (void)requestVideoState {
    [YLNetworkInterface getVideoStatusWithUserId:self.userId anchorId:[YLUserDefault userDefault].t_id roomId:self.roomId result:^(bool isSuccess) {
        if (!isSuccess) {
            //挂断
            [self clickedLivingViewEndBtn];
        }
    }];
}

//截图鉴黄  鉴定
- (void)screenShot {
    UIImage *image = _locationVideoImageView.image;
    [YLNetworkInterface qiniuPictureIdentify:image result:^(bool isPulp) {
        if (isPulp == 1) {
            [self postPulpResult];
            [self addSelfPulpShadeView];
        }
    }];
}

- (void)postPulpResult {
    NSDictionary *param = @{@"userId":[NSString stringWithFormat:@"%d", [YLUserDefault userDefault].t_id],
                            @"videoUserId":[NSString stringWithFormat:@"%d", self.userId],
                            @"videoAnchorUserId":[NSString stringWithFormat:@"%d", [YLUserDefault userDefault].t_id],
                            @"roomId":[NSString stringWithFormat:@"%d", self.roomId],
    };
    [YLNetworkInterface addVideoScreenshotInfoWithParam:param];//
}

- (void)sendPulpIMMessage {
    NSDictionary *dataDic = @{@"type" : @"pulp"};
    NSString *jsonStr = [YLJsonExtension jsonStrWitNSDictonary:dataDic];
    NSData *data =[jsonStr dataUsingEncoding:NSUTF8StringEncoding];
    TIMCustomElem *customElem = [[TIMCustomElem alloc] init];
    [customElem setData:data];
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:customElem];
    [self.c2cConversation sendMessage:msg succ:nil fail:nil];
}

- (void)addSelfPulpShadeView {
    [self sendPulpIMMessage];
    self.selfShade = [[PulpShadeView alloc] initWithSuperView:self.selfView isSelf:YES isBig:_isChangedViewTemp];
}

- (void)addOtherPulpShadeView {
    self.otherShade = [[PulpShadeView alloc] initWithSuperView:self.userView isSelf:NO isBig:!_isChangedViewTemp];
}

- (void)reSetMyPulpViewFrame {
    [self.selfShade changeSuperView:self.selfView isBig:_isChangedViewTemp];
    [self.otherShade changeSuperView:self.userView isBig:!_isChangedViewTemp];
}

- (void)pulpTimeCountDown {
    [self.selfShade pulpViewCountDown];
    if (self.selfShade.pulpCount <= 0) {
        self.selfShade = nil;
    }
    
    [self.otherShade pulpViewCountDown];
    if (self.otherShade.pulpCount <= 0) {
        self.otherShade = nil;
    }
}

- (void)brushGift:(UIImage *)headImage giftImage:(UIImage *)giftImage name:(NSString *)name giftName:(NSString *)giftName userId:(NSString *)userId {
    GiftModel *model = [[YLBrushGigft sharedInstance] modelHeadImage:headImage name:name giftName:giftName gifImage:giftImage];
    [[YLBrushGigft sharedInstance] brushUserId:userId model:model view:[UIApplication sharedApplication].keyWindow];
}

#pragma mark - Keyboard notification
- (void)keyboardShow:(NSNotification *)note {
    CGRect keyBoardRect = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat deltaY = keyBoardRect.size.height;
    [UIView animateWithDuration:[note.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue] animations:^{
        
        self.liveView.chatLivingTextView.y = APP_Frame_Height-50-deltaY;
    }];
    
}

- (void)keyboardHide:(NSNotification *)note {
    [UIView animateWithDuration:[note.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue] animations:^{
        self.liveView.chatLivingTextView.y = self.liveView.height;
    }];
    
}

- (void)receiveMessage:(NSNotification *)notification {
    
    NSMutableArray *array = [[notification userInfo] objectForKey:@"receive_msg_info_key"];
    TIMMessage *msg = array.firstObject;
    
    //判断是否是当前页面的用户发来的消息
    NSInteger msgUserId = [msg.sender integerValue];
    if (msgUserId == _userId + 10000) {
        
        TIMElem *elem = [msg getElem:0];
        if ([elem isKindOfClass:[TIMCustomElem class]]) {
            //收到礼物
            TIMCustomElem *customElem = (TIMCustomElem *)elem;
            NSString *jsonStr  = [[NSString alloc] initWithData:customElem.data encoding:NSUTF8StringEncoding];
            if ([jsonStr hasPrefix:@"serverSend&&"]) {
                jsonStr = [jsonStr stringByReplacingOccurrencesOfString:@"serverSend&&" withString:@"{"];
            }
            NSDictionary *dic = [YLJsonExtension dictionaryWithJsonString:jsonStr];
            NSString *type = dic[@"type"];
            if ([type isEqualToString:@"0"] || [type isEqualToString:@"1"]) {
                UIImageView *giftImageView = [UIImageView new];
                [giftImageView sd_setImageWithURL:[NSURL URLWithString:dic[@"gift_still_url"]] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    [self brushGift:self.liveView.anchorMatchingLivingPersonView.iconImageView.image giftImage:image name:self.liveView.anchorMatchingLivingPersonView.nickNameLb.text giftName:[NSString stringWithFormat:@"1个%@",dic[@"gift_name"]] userId:dic[@"gift_id"]];
                    [giftImageView removeFromSuperview];
                }];
                [self playGiftAnimation:dic[@"gift_gif_url"]];
            } else if ([type isEqualToString:@"pulp"]) {
                [self addOtherPulpShadeView];
            }
            
        } else {
            //更新消息
            [self updateMessage:msg];
        }
    }
    
}

#pragma mark -- Lazy loding
- (ChatLiveMeCallOtherView *)chatLiveMeCallOtherView {
    if (!_chatLiveMeCallOtherView) {
        _chatLiveMeCallOtherView = [[ChatLiveMeCallOtherView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _chatLiveMeCallOtherView;
}

- (ChatLiveOtherCallMeView *)chatLiveOtherCallMeView {
    if (!_chatLiveOtherCallMeView) {
        _chatLiveOtherCallMeView = [[ChatLiveOtherCallMeView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _chatLiveOtherCallMeView;
}

- (UIImageView *)windowBigImageView {
    if (!_windowBigImageView) {
        _windowBigImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
        _windowBigImageView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _windowBigImageView;
}

- (UserMatchingLivingView *)liveView {
    if (!_liveView) {
        _liveView = [[UserMatchingLivingView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _liveView;
}

- (AnchorMatchingLivingTempView *)livingTempView {
    if (!_livingTempView) {
        _livingTempView = [[AnchorMatchingLivingTempView alloc] initWithFrame:CGRectMake(App_Frame_Width/2 - 80, APP_Frame_Height-175, 160, 30)];
    }
    return _livingTempView;
}


#pragma mark - agora
- (void)joinChannel {
    if (![[YLZegoSession shared] hasProviderForRoom:self.roomId]) {
        __weak typeof(self) weakSelf = self;
        [[YLZegoSession shared] resolveRoom:self.roomId peerId:self.userId chatType:1 done:^(BOOL resolved, BOOL zego) {
            if (!resolved) {
                [SVProgressHUD showInfoWithStatus:@"通话状态获取失败"];
                [weakSelf clickedLivingViewEndBtn];
                return;
            }
            [weakSelf joinChannel];
        }];
        return;
    }
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        __weak typeof(self) weakSelf = self;
        [YLZegoRTC shared].delegate = (id<YLZegoRTCDelegate>)self;
        [[YLZegoRTC shared] joinRoom:self.roomId peerId:self.userId isVideo:YES localView:_liveView.smallRightTopVideoImageView remoteView:_liveView.fullVideoImageView success:^{
            [weakSelf callingSucessHandle];
        } fail:^(NSString *message) {
            [SVProgressHUD showInfoWithStatus:message];
            [weakSelf clickedLivingViewEndBtn];
        }];
        return;
    }
    [[AgoraManager shareManager] joinChannelWithRoomId:self.roomId addDelegate:self isVideo:YES success:^{
        if (self.isMeCallOther) {
            NSString *soundPath = [[NSBundle mainBundle] pathForResource:@"voice_call" ofType:@"mp3"];
            [[AgoraManager shareManager].rtcEngineKit startAudioMixing:soundPath loopback:YES replace:YES cycle:-1];
        }
        [self.cameraManager startCapture];
    } fail:^{
        [self clickedLivingViewEndBtn];
    }];
}

- (void)zegoRemoteUserJoined:(NSString *)userId {
    [[YLZegoRTC shared] attachRemoteView:_liveView.fullVideoImageView];
    [self callingSucessHandle];
}

- (void)zegoRemoteUserLeft:(NSString *)userId {
    [SVProgressHUD showInfoWithStatus:@"对方已挂断"];
    [self clickedLivingViewEndBtn];
}

- (void)zegoCallFailed:(NSString *)message {
    [SVProgressHUD showInfoWithStatus:message];
}

- (void)callingSucessHandle {
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
    }
    
    for (UIView *view in self.view.subviews) {
        [view removeFromSuperview];
    }
    
    [[YLAudioPlay shareInstance] callEndPlay];
    [[YLAudioPlay shareInstance] stopDisplayLink];
    [self.view addSubview:self.liveView];
    
    self.player = [[SVGAPlayer alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    _player.delegate = self;
    _player.loops = 1;
    _player.clearsAfterStop = YES;
    _player.userInteractionEnabled = NO;
    [self.view addSubview:_player];
    
    self.parser = [[SVGAParser alloc] init];
    
    _liveView.personHandle = _personalHandle;
    WEAKSELF
    _liveView.chatLivingTextView.ClickedSendBtnBlock = ^(NSString *content) {
        [weakSelf sendIMText:content];
    };
    
    _liveView.isUserMatching = NO;
    
    _isChatLived = YES;
    self.cameraManager.isChatLived = YES;
    
    [self startGCDTimer];
    
    //创建单聊会话
    NSString *identifier = [NSString stringWithFormat:@"%d",self.userId+10000];
    self.c2cConversation = [[TIMManager sharedInstance] getConversation:TIM_C2C receiver:identifier];
    
    NSDictionary *dic = @{@"connectUserId":@(weakSelf.userId)};
    [YLUserDefault saveDic:dic];
}

#pragma mark - AgoraRtcEngineDelegate
- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine didJoinedOfUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    NSLog(@"_____agora user joined uid:%ld", uid);
    if (uid != self.userId) return;
    
    [self callingSucessHandle];
    [engine stopAudioMixing];
    _locationVideoImageView = _liveView.smallRightTopVideoImageView;
    self.selfView = _liveView.smallRightTopVideoBlackView;
    self.userView = _liveView.fullVideoBlackView;
    [self.cameraManager setLocalView:_locationVideoImageView];
}

- (void)rtcEngine:(AgoraRtcEngineKit *)engine firstRemoteVideoDecodedOfUid:(NSUInteger)uid size: (CGSize)size elapsed:(NSInteger)elapsed {
    NSLog(@"_____agora user firstRemoteVideo uid:%ld", uid);
    [[AgoraManager shareManager] setRemoteViewWithId:uid view:_liveView.fullVideoImageView];
}

- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine didOfflineOfUid:(NSUInteger)uid reason:(AgoraUserOfflineReason)reason {
    NSLog(@"_____agora user Offline uid:%ld  reason:%lu", uid, (unsigned long)reason);
    if (uid == self.userId) {
        [SVProgressHUD showInfoWithStatus:@"对方已挂断"];
        [self clickedLivingViewEndBtn];
    }
}

- (void)rtcEngineConnectionDidLost:(AgoraRtcEngineKit * _Nonnull)engine {
    [SVProgressHUD showInfoWithStatus:@"agora连接超时"];
}

- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine didVideoMuted:(BOOL)muted byUid:(NSUInteger)uid  {
    if (uid != self.userId) return;
        
    if (muted) {
        //关闭了视频流
        //关闭右上角的视图,主播的视图变回满屏视图
        [self.view addSubview:self.livingTempView];
        [self.cameraManager setLocalView:_liveView.smallRightTopVideoImageView];
        [[AgoraManager shareManager] setRemoteViewWithId:uid view:_liveView.fullVideoImageView];
        
        _liveView.smallRightTopVideoBlackView.backgroundColor = [UIColor clearColor];
        _liveView.fullVideoBlackView.backgroundColor = [UIColor blackColor];
        _isChangedViewTemp = NO;
        _liveView.smallRightTopVideoBlackView.userInteractionEnabled = NO;
    } else {
        //开启了视频流
        [_livingTempView removeFromSuperview];
        _liveView.smallRightTopVideoBlackView.backgroundColor = [UIColor clearColor];
        _liveView.fullVideoBlackView.backgroundColor = [UIColor clearColor];
        _liveView.smallRightTopVideoBlackView.userInteractionEnabled = YES;
    }
}

#pragma mark - FU camera
- (FUCameraManager *)cameraManager {
    if (!_cameraManager) {
        _cameraManager = [[FUCameraManager alloc] init];
        [_cameraManager setLocalView:self.windowBigImageView];
    }
    return _cameraManager;
}


@end

//
//  UserMatchingViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingViewController.h"
#import "UserMatchingPersonView.h"
#import "UserMatchingTempView.h"
#import "UserMatchingAnimationView.h"
#import "UserMatchingInfoView.h"
#import "UserMatchingActionView.h"
#import "UserMatchingLivingView.h"
#import "YLTapGesture.h"
#import "YLInsufficientManager.h"
#import "YLRechargeVipController.h"
#import "UIAlertCon+Extension.h"
#import "YLValidExtension.h"
#import "ZYGiftRedEnvep.h"
#import "YLJsonExtension.h"
#import "GiftModel.h"
#import "YLBrushGigft.h"
#import "YLAudioPlay.h"
#import "liveSuffiView.h"
#import <PLPlayerKit/PLPlayerKit.h>
#import "VIPRechargeViewController.h"

#import "SVGAParser.h"
#import "SVGAPlayer.h"

#import "BanRecordingManager.h"

@interface UserMatchingViewController ()
<
PLPlayerDelegate,
SVGAPlayerDelegate
>

//七牛视频流播放
@property (nonatomic, strong) PLPlayer  *player;
//接通视频试图
@property (nonatomic, strong) UserMatchingLivingView    *liveView;
//主播信息
@property (nonatomic, strong) UserMatchingPersonView    *personView;
//提示
@property (nonatomic, strong) UserMatchingTempView      *tempView;
//中间动画
@property (nonatomic, strong) UserMatchingAnimationView *annimationView;
//主播地址，年龄，个性签名
@property (nonatomic, strong) UserMatchingInfoView      *infoView;
//操作按钮
@property (nonatomic, strong) UserMatchingActionView    *actionView;
//余额不足
@property (nonatomic, strong) liveSuffiView             *suffiView;
//取消按钮
@property (nonatomic, strong) UIButton      *cancelBtn;
//模糊背景
@property (nonatomic, strong) UIImageView   *bgImageView;
//主播数据
@property (nonatomic, strong) UserMatchingAnchorModel   *anchorModel;
//匹配显示主播计时器
@property (nonatomic, strong) dispatch_source_t matchTimer;
//匹配拉流超时计时器
@property (nonatomic, strong) dispatch_source_t matchTimeOutTimer;
//切换大小画面标识
@property (nonatomic, assign) BOOL              isChangedViewTemp;

@property (nonatomic, strong) UIView           *playerBgView;

/** 视频时聊天信息 */
@property (nonatomic, strong) TIMConversation *c2cConversation;
/** 收到的上一条消息 */
@property (nonatomic, strong) TIMMessage      *lastMessage;

@property (nonatomic, assign) NSInteger       otherUserId;
//礼物特效
@property (nonatomic, strong) SVGAParser    *parser;
@property (nonatomic, strong) SVGAPlayer    *gitfAnimationPlayer;

//tiLive
@property (nonatomic, strong) CIContext      *temporaryContext;
@property (nonatomic, strong) UIImageView    *locationVideoImageView;

@end

@implementation UserMatchingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self setupUI];
    
    
    
    [self getDataWithMatchAnthor];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self.navigationController setNavigationBarHidden:YES];
    
    
    
    
    //金币耗尽，系统挂断
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(clickedLivingViewEndBtn) name:@"videoIsOnHangupNoti" object:nil];
    //余额不足
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(coinsCannotPayVideochat) name:@"liveInsuffiveNoti" object:nil];
    //键盘通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardHide:) name:UIKeyboardWillHideNotification object:nil];
    //视频接通后的系统消息通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(addSystemMsg:) name:@"ChatLivingSystemMsgNotification" object:nil];
    
    //收到新消息的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
    
    [[BanRecordingManager shareManager]addBanScreenRecordingNotification];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[ZYGiftRedEnvep shareInstance] hideBlackMaskView];
    
    [[BanRecordingManager shareManager] removeBanScreenRecordingNotification];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

#pragma mark -- UI
- (void)setupUI {
    self.view.backgroundColor = [UIColor blackColor];
    
    [self.view addSubview:self.personView];
    
    [self.view addSubview:self.tempView];
    
    [self.view addSubview:self.annimationView];
    
    [self.view addSubview:self.bgImageView];
    
    [self.view addSubview:self.infoView];
    [_infoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(0);
        make.bottom.equalTo(self.view).offset(-145);
        make.size.mas_equalTo(CGSizeMake(App_Frame_Width, 55));
    }];
    
    
    [self.view addSubview:self.actionView];
    
    [_actionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(0);
        make.bottom.equalTo(self.view).offset(-45);
        make.size.mas_equalTo(CGSizeMake(App_Frame_Width, 60));
    }];
    
    self.playerBgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    _playerBgView.clipsToBounds = YES;

    [self.view addSubview:self.playerBgView];
    [self.view insertSubview:self.playerBgView atIndex:0];
    
    //取消
    self.cancelBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-60, SafeAreaTopHeight-44, 60, 60) text:nil font:15.0f textColor:[UIColor whiteColor] normalImg:@"Matching_cancel" highImg:nil selectedImg:nil];
    [_cancelBtn addTarget:self action:@selector(clickedCancelBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_cancelBtn];
    
    //添加事件
    [YLTapGesture addTaget:self sel:@selector(clickedFollowBtn) view:self.personView.followBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedFollowBtn) view:self.liveView.userMatchingLivingPersonView.followBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedRefreshBtn) view:_actionView.refreshBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedVideoBtn) view:_actionView.videoBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewSwitchBtn) view:self.liveView.userMatchingLivingActionView.switchBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewChangeBtn) view:_liveView.userMatchingLivingActionView.changeBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewEndBtn) view:_liveView.userMatchingLivingActionView.endBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewGiftBtn) view:_liveView.userMatchingLivingActionView.giftBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewVoiceBtn) view:_liveView.userMatchingLivingActionView.voiceBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewMsgBtn) view:_liveView.userMatchingLivingActionView.msgBtn];
    [YLTapGesture tapGestureTarget:self sel:@selector(clickedLivingViewSmallBlackView) view:_liveView.smallRightTopVideoBlackView];
    
    [self centerImageViewAnimation];
    
    [self performSelector:@selector(lineViewAnimation) withObject:nil afterDelay:.5];
}


- (void)initWithRoomUI {
    
    self.locationVideoImageView = _liveView.smallRightTopVideoImageView;
}

- (void)clearSubviews {
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
    }
    
    if (_matchTimeOutTimer) {
        dispatch_source_cancel(self.matchTimeOutTimer);
    }
    
    if (_player) {
        [_player stop];
        [_player.playerView removeFromSuperview];
        _player = nil;
    }
}

- (void)addSystemMsg:(NSNotification *)notification {
    NSString *strMsg  = notification.object;
    [_liveView chatLivingMsgListData:strMsg isSelf:NO isSystemMsg:YES];
}

#pragma mark -- Net
- (void)getDataWithMatchAnthor {
    
    [self clearSubviews];
    
    _annimationView.timeLb.text = @"5";
    _infoView.lineView.hidden = NO;
    _infoView.bottomLineView.hidden = NO;
    _bgImageView.hidden = NO;
    _actionView.videoBtn.enabled = NO;
    _infoView.addressLb.hidden = YES;
    _infoView.ageLb.hidden  = YES;
    _infoView.descLb.hidden = YES;
    _tempView.hidden = YES;
    
    WEAKSELF
    [YLNetworkInterface getSpeedMatchAnthor:[YLUserDefault userDefault].t_id block:^(UserMatchingAnchorModel *model) {
        if (model) {
            weakSelf.anchorModel = model;
            //七牛视频
            PLPlayerOption *option = [PLPlayerOption defaultOption];
            [option setOptionValue:@15 forKey:PLPlayerOptionKeyTimeoutIntervalForMediaPackets];
            NSURL *url = [NSURL URLWithString:model.rtmp];
            weakSelf.player = [PLPlayer playerWithURL:url option:option];
            weakSelf.player.delegate = self;
            [weakSelf.playerBgView addSubview:self.player.playerView];
            [weakSelf.playerBgView insertSubview:self.player.playerView atIndex:0];
            [weakSelf.player play];
            
            //开启超时计时器
            [weakSelf startMatchingTimeOutGCDTimer];
            
        }
    }];
}

- (void)postDataWithFollow {
    WEAKSELF
    [YLNetworkInterface addAttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_anchorModel.t_id block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.anchorModel.isFollow = 1;
            [weakSelf.personView.followBtn setTitle:@"已关注" forState:UIControlStateNormal];
            [weakSelf.liveView.userMatchingLivingPersonView.followBtn setTitle:@"已关注" forState:UIControlStateNormal];
        }
    }];
}

- (void)postDataWithFollowed {

    WEAKSELF
    [YLNetworkInterface cancelAtttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_anchorModel.t_id  block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.anchorModel.isFollow = 0;
            [weakSelf.personView.followBtn setTitle:@"关注" forState:UIControlStateNormal];
            [weakSelf.liveView.userMatchingLivingPersonView.followBtn setTitle:@"关注" forState:UIControlStateNormal];
        }
    }];
}

- (void)postDataWithVideoBeginTiming {
    
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) {
        [UIAlertCon_Extension seeWeixinOrPhone:@"此App会在视频聊天服务中访问您的相机权限" type:UIAlertControllerStyleAlert controller:self delSel:^(UIAlertAction *okSel) {
            NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
                [[UIApplication sharedApplication] openURL:settingsURL];
            }
        } oktittle:@"去开启"];
        return;
    } else {
        BOOL isOpenMicro = [YLValidExtension judgeMicrophone];
        
        if (!isOpenMicro) {
            [UIAlertCon_Extension seeWeixinOrPhone:@"此App会在视频聊天服务中访问您的麦克风权限" type:UIAlertControllerStyleAlert controller:self delSel:^(UIAlertAction *okSel) {
                NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
                if([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
                    [[UIApplication sharedApplication] openURL:settingsURL];
                }
            } oktittle:@"去开启"];
            return;
        }
    }
    
    [SVProgressHUD showWithStatus:@"正在连接中..."];
    _actionView.videoBtn.enabled = NO;
    WEAKSELF
    [YLNetworkInterface videoCharBeginTimingAnthorId:(int)self.anchorModel.t_id userId:[YLUserDefault userDefault].t_id roomId:(int)_anchorModel.roomId chatType:1 block:^(int code) {
        if (code == 1) {
            //去加入主播的房间
            [YLUserDefault saveConnet:YES];
            
//            
            
        } else if (code == -1) {
            weakSelf.actionView.videoBtn.enabled = YES;
            [SVProgressHUD dismiss];
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        } else if (code == -4) {
            weakSelf.actionView.videoBtn.enabled = YES;
            weakSelf.tempView.hidden = NO;
        } else {
            weakSelf.actionView.videoBtn.enabled = YES;
            [SVProgressHUD dismiss];
        }
    }];
}

- (void)sendIMText:(NSString *)text {
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:text];
    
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
- (void)clickedCancelBtn {
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
        _matchTimer = nil;
    }
    
    if (_matchTimeOutTimer) {
        dispatch_source_cancel(_matchTimeOutTimer);
        _matchTimeOutTimer = nil;
    }
    
    if (_player) {
        [_player stop];
        [_player.playerView removeFromSuperview];
        _player = nil;
    }
    
    [self dismissViewControllerAnimated:YES completion:^{
    }];
}

- (void)clickedFollowBtn {
    if (_anchorModel.isFollow == 0) {
        [self postDataWithFollow];
    } else {
        [self postDataWithFollowed];
    }
}

- (void)clickedRefreshBtn {
    [self getDataWithMatchAnthor];
}

- (void)clickedVideoBtn {
    
    [self postDataWithVideoBeginTiming];
}

- (void)clickedLivingViewSwitchBtn {
    if (_liveView.userMatchingLivingActionView.switchBtn.selected) {
        _liveView.userMatchingLivingActionView.switchBtn.selected = NO;
        _liveView.userMatchingLivingActionView.tempLb.text = @"关闭摄像头";
        [YLUserDefault saveLocalVideo:YES];
        _liveView.smallRightTopVideoBlackView.backgroundColor = [UIColor clearColor];
        _liveView.fullVideoBlackView.backgroundColor = [UIColor clearColor];
        
        //开启摄像头之后能切换
        _liveView.smallRightTopVideoBlackView.userInteractionEnabled = YES;
        
    } else {
        //关闭右上角的视图,主播的视图变回满屏视图
        self.locationVideoImageView = _liveView.smallRightTopVideoImageView;
        
        _liveView.smallRightTopVideoBlackView.backgroundColor = [UIColor blackColor];
        _liveView.fullVideoBlackView.backgroundColor = [UIColor clearColor];
        
        _isChangedViewTemp = NO;
        //关闭摄像头之后不能切换
        _liveView.smallRightTopVideoBlackView.userInteractionEnabled = NO;
        
        _liveView.userMatchingLivingActionView.switchBtn.selected = YES;
        _liveView.userMatchingLivingActionView.tempLb.text = @"开启摄像头";
        [YLUserDefault saveLocalVideo:NO];
        
        
    }
}

- (void)clickedLivingViewChangeBtn {
}

- (void)clickedLivingViewEndBtn {
    //提示音
    [[YLAudioPlay shareInstance] callEndPlay];
    [YLNetworkInterface breakLinkRoomId:(int)_anchorModel.roomId];
    
    [YLUserDefault saveConnet:NO];
    
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
        _matchTimer = nil;
    }
    
    [self dismissViewControllerAnimated:YES completion:^{
        [[NSNotificationCenter defaultCenter] postNotificationName:@"inputStarRateVCNoti" object:nil];
    }];
    
}

- (void)clickedLivingViewVoiceBtn {
    _liveView.userMatchingLivingActionView.voiceBtn.selected = !_liveView.userMatchingLivingActionView.voiceBtn.selected;
}

- (void)clickedLivingViewMsgBtn {
    [_liveView.chatLivingTextView.textView becomeFirstResponder];
}

- (void)clickedLivingViewGiftBtn {
    //获取im数据
    UIImage *headImage = [UIImage imageNamed:@"default"];
    
    [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_otherUserId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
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
            
//            NSString *json = [YLJsonExtension jsonStrWitNSDictonary:dic];
//            NSData *data =[json dataUsingEncoding:NSUTF8StringEncoding];
//            
//            //发送消息
//            TIMCustomElem *customElem = [[TIMCustomElem alloc] init];
//            [customElem setData:data];
//            
//            TIMMessage *msg = [[TIMMessage alloc] init];
//            [msg addElem:customElem];
//            
//            TIMOfflinePushInfo *pushInfo = [[TIMOfflinePushInfo alloc] init];
//            pushInfo.desc = @"打赏了你一个礼物，快去看看吧";
//            [msg setOfflinePushInfo:pushInfo];
//            
//            [self.c2cConversation sendMessage:msg succ:^(){
//                
//            }fail:^(int code, NSString * err) {
//                
//            }];
        }
    }];
}

- (void)clickedLivingViewSmallBlackView {
    //切换画面
    if (!_isChangedViewTemp) {
        //切换为用户大图，主播小图
        self.locationVideoImageView = _liveView.fullVideoImageView;
    } else {
        //切换为主播大图，用户小图
        self.locationVideoImageView = _liveView.smallRightTopVideoImageView;
    }
    _isChangedViewTemp = !_isChangedViewTemp;
}

- (void)clickedMoreMoneyBtn {
    YLRechargeVipController *rechargeVC = [YLRechargeVipController new];
    [self.navigationController pushViewController:rechargeVC animated:YES];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
    _liveView.msgListVC.view.hidden = !_liveView.msgListVC.view.hidden;
}

- (void)brushGift:(UIImage *)headImage giftImage:(UIImage *)giftImage name:(NSString *)name giftName:(NSString *)giftName userId:(NSString *)userId {
    GiftModel *model = [[YLBrushGigft sharedInstance] modelHeadImage:headImage name:name giftName:giftName gifImage:giftImage];
    [[YLBrushGigft sharedInstance] brushUserId:userId model:model view:[UIApplication sharedApplication].keyWindow];
}

- (void)coinsCannotPayVideochat {
    NSArray *xibArray = [[NSBundle mainBundle]loadNibNamed:@"liveSuffiView" owner:nil options:nil];
    self.suffiView = xibArray[0];
    [self.view addSubview:_suffiView];
    [_suffiView cordius];
    
    //忽略
    [YLTapGesture addTaget:self sel:@selector(closeSuffiview) view:_suffiView.cancelBtn];
    //充值
    [YLTapGesture addTaget:self sel:@selector(clickedMoreMoneyBtn) view:_suffiView.rechargeBtn];
    
    [_suffiView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(App_Frame_Width/2. - 310/2.);
        make.top.mas_equalTo(APP_Frame_Height/2. - 147/2.);
        make.width.mas_equalTo(310);
        make.height.mas_equalTo(147);
    }];
}

- (void)closeSuffiview {
    [self.suffiView removeFromSuperview];
}

- (void)lineViewAnimation {

    [UIView animateWithDuration:0.4 animations:^{
        // transform 使...变形
        // CGAffineTransformMakeScale(1.2, 1.2) 缩放的比例 缩放为原来的1.2倍
        self.infoView.lineView.transform = CGAffineTransformMakeScale(2.5, 1.0);
    } completion:^(BOOL finished) {
        // 完成后要将视图还原
        // CGAffineTransformIdentity
        [UIView animateWithDuration:0.4 animations:^{
            self.infoView.lineView.transform = CGAffineTransformIdentity;
        }];
        [self performSelector:@selector(lineViewAnimation) withObject:nil afterDelay:0.4];
    }];
}

- (void)centerImageViewAnimation {
    CABasicAnimation *layer = [CABasicAnimation animationWithKeyPath:@"transform.rotation"];
    layer.toValue = @(2*M_PI);
    layer.duration = 5;
    layer.removedOnCompletion = false;
    layer.repeatCount = MAXFLOAT;
    [_annimationView.animationImageView.layer addAnimation:layer forKey:nil];
}

- (void)startMatchingGCDTimer {
    WEAKSELF
    __block NSInteger count = 7;
    dispatch_queue_t queue  = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (count == 1) {
                [self getDataWithMatchAnthor];
            } else {
                count --;
                NSString *time = [NSString stringWithFormat:@"%lu",(unsigned long)count];
                weakSelf.annimationView.timeLb.text = time;
            }

            
        });
    });
    dispatch_resume(_matchTimer);
}

- (void)startMatchingTimeOutGCDTimer {
    
    __block NSInteger timeOutCount = 2;
    dispatch_queue_t queue  = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimeOutTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimeOutTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimeOutTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            
            if (timeOutCount == 0) {
                [self getDataWithMatchAnthor];
            } else {
                timeOutCount--;
            }
            
        });
    });
    dispatch_resume(_matchTimeOutTimer);
}

- (void)startLivingGCDTimer {
    WEAKSELF
    __block NSInteger timeCount = 0;
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            timeCount++;
            NSString *time = [NSString stringWithFormat:@"%lu",(unsigned long)timeCount];
            weakSelf.liveView.userMatchingLivingActionView.timeLb.text = [SLHelper getHHMMSSFromSS:time];
            
        });
    });
    dispatch_resume(_matchTimer);
}

#pragma mark -- Delegate
- (void)player:(nonnull PLPlayer *)player statusDidChange:(PLPlayerStatus)state {

    if (state == PLPlayerStatusPlaying) {
        
        if (_matchTimeOutTimer) {
            dispatch_source_cancel(self.matchTimeOutTimer);
        }
        
        _infoView.lineView.hidden = YES;
        _infoView.bottomLineView.hidden = YES;
        _bgImageView.hidden = YES;
        _actionView.videoBtn.enabled = YES;
        _infoView.addressLb.hidden = NO;
        _infoView.ageLb.hidden  = NO;
        _infoView.descLb.hidden = NO;
        [_infoView initWithData:_anchorModel];
        [_personView initWithData:_anchorModel];
        //开启倒计时
        [self startMatchingGCDTimer];

    }
}



- (void)playGiftAnimation:(NSString *)gifUrl {
    [self.parser parseWithURL:[NSURL URLWithString:gifUrl] completionBlock:^(SVGAVideoEntity * _Nullable videoItem) {
        if (videoItem != nil) {
            self.gitfAnimationPlayer.videoItem = videoItem;
            [self.gitfAnimationPlayer startAnimation];
        }
    } failureBlock:nil];
}



- (CIContext *)temporaryContext {
    if (!_temporaryContext) {
        _temporaryContext = [CIContext contextWithOptions:nil];
    }
    return _temporaryContext;
}

- (void)transBufferToImage:(CVImageBufferRef)imageBuffer {
    
    CIImage *ciImage = [CIImage imageWithCVPixelBuffer:imageBuffer];
    if (ciImage == nil) {
        return;
    }
    CGFloat imageWidth = CVPixelBufferGetWidth(imageBuffer);
    CGFloat imageHeight = CVPixelBufferGetHeight(imageBuffer);
    CGImageRef videoImage = [self.temporaryContext createCGImage:ciImage fromRect:CGRectMake(0, 0, imageWidth, imageHeight)];
    if (videoImage == nil) {
        CVPixelBufferRelease(imageBuffer);
        return;
    }
    UIImage *image = [[UIImage alloc] initWithCGImage:videoImage];
    CGImageRelease(videoImage); // 释放videoImage，否则会存在内存泄漏
    dispatch_async(dispatch_get_main_queue(), ^{
        self.locationVideoImageView.image = image;
    });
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
    if (msgUserId == _otherUserId + 10000) {
        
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
                    [self brushGift:self.liveView.userMatchingLivingPersonView.iconImageView.image giftImage:image name:self.liveView.userMatchingLivingPersonView.nickNameLb.text giftName:[NSString stringWithFormat:@"1个%@",dic[@"gift_name"]] userId:dic[@"gift_id"]];
                    [giftImageView removeFromSuperview];
                }];
                [self playGiftAnimation:dic[@"gift_gif_url"]];
            }
            
            
        } else {
            //更新消息
            [self updateMessage:msg];
        }
    }
    
}


#pragma mark -- Lazy loding
- (UserMatchingPersonView *)personView {
    if (!_personView) {
        _personView = [[UserMatchingPersonView alloc] initWithFrame:CGRectMake(0, SafeAreaTopHeight-44, App_Frame_Width, 50)];
    }
    return _personView;
}

- (UserMatchingTempView *)tempView {
    if (!_tempView) {
        _tempView = [[UserMatchingTempView alloc] initWithFrame:CGRectMake(0, SafeAreaTopHeight-44 + 55, App_Frame_Width, 25)];
    }
    return _tempView;
}

- (UserMatchingAnimationView *)annimationView {
    if (!_annimationView) {
        _annimationView = [[UserMatchingAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
        _annimationView.center = CGPointMake(App_Frame_Width * 0.5, APP_Frame_Height * 0.5);
    }
    return _annimationView;
}

- (UserMatchingInfoView *)infoView {
    if (!_infoView) {
        _infoView = [[UserMatchingInfoView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 55)];
    }
    return _infoView;
}

- (UserMatchingActionView *)actionView {
    if (!_actionView) {
        _actionView = [[UserMatchingActionView alloc] initWithFrame:CGRectZero];
    }
    return _actionView;
}

- (UserMatchingLivingView *)liveView {
    if (!_liveView) {
        _liveView = [[UserMatchingLivingView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _liveView;
}

- (UIImageView *)bgImageView {
    if (!_bgImageView) {
        _bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
        _bgImageView.image = IChatUImage(@"Matching_bg");
    }
    return _bgImageView;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end

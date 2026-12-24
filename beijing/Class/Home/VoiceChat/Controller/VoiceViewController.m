//
//  VoiceViewController.m
//  beijing
//
//  Created by 黎 涛 on 2019/9/20.
//  Copyright © 2019 zhou last. All rights reserved.
//

// vc
#import "VoiceViewController.h"
#import "YLRechargeVipController.h"
#import "YLReportController.h"
#import "VIPRechargeViewController.h"
// view
#import "liveSuffiView.h"
// other
#import "UIButton+LXMImagePosition.h"
#import "YLInsufficientManager.h"
#import "YLAudioPlay.h"
#import "YLTapGesture.h"
#import "NewMessageAlertView.h"
#import "LXTAlertView.h"
#import "CacheManager.h"
#import <QCloudCore/QCloudCore.h>
#import <QCloudCOSXML/QCloudCOSXML.h>
#import "JChatConstants.h"
#import "VoiceActionView.h"
#import "ZYGiftRedEnvep.h"
#import "GiftModel.h"
#import "YLBrushGigft.h"
#import "YLJsonExtension.h"
#import "SVGAParser.h"
#import "SVGAPlayer.h"
#import "YLR2Uploader.h"
#import "YLZegoSession.h"
#import "YLZegoRTC.h"

@interface VoiceViewController ()
<
VoiceActionViewDelegate,
SVGAPlayerDelegate,
AgoraRtcEngineDelegate,
YLZegoRTCDelegate
>

@property (nonatomic, strong) UIImageView *bgImageView;
@property (nonatomic, strong) UIImageView *headImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UILabel *tipLabel;
@property (nonatomic, strong) UILabel *connectLabel;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIButton *hangupBtn;  //挂断
@property (nonatomic, strong) UIButton *answerBtn;  //接听

@property (nonatomic, strong) dispatch_source_t matchTimer;
//余额不足
@property (nonatomic, strong) liveSuffiView             *suffiView;

@property (nonatomic, strong) VoiceActionView           *voiceActionView;

@property (nonatomic, strong) UIImageView *otherImageView;
@property (nonatomic, strong) UIImageView *selfHeadImageV;
@property (nonatomic, strong) UIImageView *cycleImageView;
@property (nonatomic, copy) NSString *recordingPath;
@property (nonatomic, copy) NSString *beginTime;

/** 视频时聊天信息 */
@property (nonatomic, strong) TIMConversation *c2cConversation;

/** 收到的上一条消息 */
@property (nonatomic, strong) TIMMessage      *lastMessage;

//礼物特效
@property (nonatomic, strong) SVGAParser    *parser;
@property (nonatomic, strong) SVGAPlayer    *player;

@end

@implementation VoiceViewController

#pragma mark - vc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    
    [self setSubViews];
    [self changedVoiceType];
    
    if (self.voiceType == VoiceTypeCallOther) {
        [self joinChannelIsCallOther:YES];
        [self startMatchingGCDTimer];
    }
    
    [self addNotification];
    
    self.player = [[SVGAPlayer alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    _player.delegate = self;
    _player.loops = 1;
    _player.clearsAfterStop = YES;
    _player.userInteractionEnabled = NO;
    [self.view addSubview:_player];
    
    self.parser = [[SVGAParser alloc] init];
    
    //创建单聊会话
    NSString *identifier = [NSString stringWithFormat:@"%ld",_otherId+10000];
    self.c2cConversation = [[TIMManager sharedInstance] getConversation:TIM_C2C receiver:identifier];
    
    [[NewMessageAlertView shareView] stopAnimation];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
    
    //状态栏颜色
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

    
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;
    } else {
        // Fallback on earlier versions
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    }
}

#pragma mark - not
- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveHangupMessage) name:@"voiceHangupNot" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(coinsCannotPayVideochat) name:@"liveInsuffiveNoti" object:nil];
    
    //消息
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
}

- (void)receiveHangupMessage {
    [self uploadRecordingFile];
    
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
    }
        
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
    [[VoiceManager shareManager] receiveHangupMessage];
    [self leaveVoiceMedia];
    [self dismissViewControllerAnimated:YES completion:nil];
    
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

#pragma mark -- Net
- (void)getDataWithAnthor {
    WEAKSELF
    //lsl update start
    [YLNetworkInterface getUserInfoByIdUser:_otherId block:^(personalCenterHandle *handle) {
        NSDictionary *dic = [handle mj_keyValues];
        weakSelf.userInfo = dic;
        [weakSelf setImageAndName];
    }];
    //lsl update end

}

- (void)postDataWithFollow {
    WEAKSELF
    [YLNetworkInterface addAttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_otherId block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.voiceActionView.followBtn.selected = YES;
            [weakSelf.voiceActionView.followBtn setTitle:@"已关注" forState:0];
            [weakSelf.voiceActionView.followBtn setTitle:@"已关注" forState:UIControlStateSelected];
            [weakSelf.voiceActionView.followBtn setImagePosition:2 spacing:6];
        }
    }];
}

- (void)postDataWithFollowed {

    WEAKSELF
    [YLNetworkInterface cancelAtttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_otherId  block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.voiceActionView.followBtn.selected = NO;
            [weakSelf.voiceActionView.followBtn setTitle:@"关注" forState:0];
            [weakSelf.voiceActionView.followBtn setTitle:@"关注" forState:UIControlStateSelected];
            [weakSelf.voiceActionView.followBtn setImagePosition:2 spacing:6];
        }
    }];
}

- (void)setArc4randomHeadImageFrame {
    int width = arc4random() % (11)+40;
    int x_x = App_Frame_Width-width-20;
    int x = arc4random() % (x_x)+10;
    int y_y = APP_Frame_Height-220-width;
    int y = arc4random() % (y_y)+110;
    CGRect newRect = CGRectMake(x, y, width, width);
    CGRect headRect = CGRectMake(self.selfHeadImageV.x-20, self.selfHeadImageV.y-20, self.selfHeadImageV.width+40, self.selfHeadImageV.height+40);
    BOOL isCross = CGRectIntersectsRect(newRect, headRect);
    while (isCross) {
        x = arc4random() % (x_x)+10;
        y = arc4random() % (y_y)+130;
        newRect = CGRectMake(x, y, width, width);
        isCross = CGRectIntersectsRect(newRect, headRect);
    }
    self.otherImageView.frame = CGRectMake(x, y, width, width);
    self.otherImageView.layer.cornerRadius = width/2;
    self.otherImageView.layer.borderWidth = 1;
    self.otherImageView.layer.borderColor = UIColor.whiteColor.CGColor;
}

#pragma mark - net
- (void)loadTime {
    // 调用计时开始接口
    BOOL isUser = YES;
    int userId;
    int anchorId;
    if ([YLUserDefault userDefault].t_role == 1) {
        isUser = NO;
    }
    if (isUser) {
        //用户呼叫主播
        userId  = [YLUserDefault userDefault].t_id;
        anchorId = (int)_otherId;
    } else {
        //主播呼叫用户
        userId  = (int)_otherId;
        anchorId = [YLUserDefault userDefault].t_id;
    }
    [YLNetworkInterface videoCharBeginTimingAnthorId:anchorId userId:userId roomId:_roomId chatType:2 block:^(int code) {
        if (code == 1) {
            [self joinChannelIsCallOther:NO];
        } else if (code == -1) {
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        } else {
            if (code == -7) {
                [LXTAlertView videoVIPAlert];
            } else {
                [[VoiceManager shareManager] hangupVoiceWithOtherId:self.otherId];
                [self leaveVoiceMedia];
                [self dismissViewControllerAnimated:YES completion:nil];
            }
        }
    }];
}

#pragma mark - cust delegate
- (void)didSelectVoiceActionViewWithBtn:(NSInteger)tag {
    if (tag == 0) {
        //举报
        YLReportController *reportVC = [[YLReportController alloc] init];
        reportVC.title = @"举报";
        reportVC.godId = (int)_otherId;
        [self.navigationController pushViewController:reportVC animated:YES];
    } else if (tag == 1) {
        //静音
        _voiceActionView.muteBtn.selected = !_voiceActionView.muteBtn.selected;
        if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
            [[YLZegoRTC shared] muteLocalAudio:_voiceActionView.muteBtn.selected];
        } else {
            [[AgoraManager shareManager] muteLocalAudioStream:_voiceActionView.muteBtn.selected];
        }
        
    } else if (tag == 2) {
        //免提
        _voiceActionView.voiceBtn.selected = !_voiceActionView.voiceBtn.selected;
        if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
            [[YLZegoRTC shared] setSpeaker:_voiceActionView.voiceBtn.selected];
        } else {
            [[AgoraManager shareManager].rtcEngineKit setEnableSpeakerphone:_voiceActionView.voiceBtn.selected];
        }
    } else if (tag == 3) {
        //关注
        if (_voiceActionView.followBtn.selected) {
            [self postDataWithFollowed];
        } else {
            [self postDataWithFollow];
        }
    } else if (tag == 4) {
        //礼物
        [self clickedLivingViewGiftBtn];
    } else {
        //充值
        YLRechargeVipController *rechargeVC = [YLRechargeVipController new];
        [self.navigationController pushViewController:rechargeVC animated:YES];
    }
}

- (void)clickedLivingViewGiftBtn {
    UIImage *headImage = [UIImage imageNamed:@"default"];
    
    [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_otherId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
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

- (void)brushGift:(UIImage *)headImage giftImage:(UIImage *)giftImage name:(NSString *)name giftName:(NSString *)giftName userId:(NSString *)userId {
    GiftModel *model = [[YLBrushGigft sharedInstance] modelHeadImage:headImage name:name giftName:giftName gifImage:giftImage];
    [[YLBrushGigft sharedInstance] brushUserId:userId model:model view:[UIApplication sharedApplication].keyWindow];
}


- (void)clickedMoreMoneyBtn {
    if (self.suffiView) {
        [self.suffiView removeFromSuperview];
    }    
    YLRechargeVipController *rechargeVC = [YLRechargeVipController new];
    [self.navigationController pushViewController:rechargeVC animated:YES];
}

#pragma mark - timer
- (void)startMatchingGCDTimer {
    //倒计时30s，没人接听就挂断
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
                [weakSelf hangupVoice];
            }
        });
    });
    dispatch_resume(_matchTimer);
}

- (void)startTimer {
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
            weakSelf.timeLabel.text = [SLHelper getHHMMSSFromSS:time];
            
            //轮询
            if (timeCount > 1 && timeCount%30 == 0) {
                [self requestVideoState];
                [[YLZegoSession shared] syncClock:self.roomId];
            }
        });
    });
    dispatch_resume(_matchTimer);
}

- (void)requestVideoState {
    BOOL isUser = YES;
    if ([YLUserDefault userDefault].t_role == 1) {
        isUser = NO;
    }
    int userId;
    int anchorId;
    if (isUser) {
        //用户呼叫主播
        userId  = [YLUserDefault userDefault].t_id;
        anchorId = (int)_otherId;
    } else {
        //主播呼叫用户
        userId  = (int)_otherId;
        anchorId = [YLUserDefault userDefault].t_id;
    }
    [YLNetworkInterface getVideoStatusWithUserId:userId anchorId:anchorId roomId:self.roomId result:^(bool isSuccess) {
        if (!isSuccess) {
            //挂断
            [self hangupVoice];
        }
    }];
}

#pragma mark - func
- (void)changedVoiceType {
    if (_voiceType == VoiceTypeCallOther) {
        _connectLabel.hidden = YES;
        _timeLabel.hidden = YES;
        _answerBtn.hidden = YES;
        _tipLabel.hidden = NO;
        _hangupBtn.x = (App_Frame_Width-70)/2;
    } else if (_voiceType == VoiceTypeNewVoice) {
        _connectLabel.hidden = YES;
        _timeLabel.hidden = YES;
        _answerBtn.hidden = NO;
        _tipLabel.hidden = YES;
        _hangupBtn.x = (App_Frame_Width/2-70)/2-20;
    } else if (_voiceType == VoiceTypeConnect) {
        _connectLabel.hidden = NO;
        _timeLabel.hidden = NO;
        _answerBtn.hidden = YES;
        _tipLabel.hidden = YES;
        _hangupBtn.x = (App_Frame_Width-70)/2;
    }
}

- (void)hangupButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    [LXTAlertView alertViewWithTitle:@"" message:@"你确定退出聊天吗？" cancleTitle:@"狠心挂断" sureTitle:@"再聊一会" sureHandle:^{
        
    } cancleHandle:^{
        [self hangupVoice];
    }];
}

- (void)hangupVoice {
    
    [LXTAlertView dismiss:^{
        [self uploadRecordingFile];
        
        // 挂断
        if (self.matchTimer) {
            dispatch_source_cancel(self.matchTimer);
        }
        
        [self.cycleImageView.layer removeAllAnimations];
        [[NSNotificationCenter defaultCenter] removeObserver:self];
        
        [[VoiceManager shareManager] hangupVoiceWithOtherId:self.otherId];
        [self leaveVoiceMedia];
        [self dismissViewControllerAnimated:YES completion:nil];
    }];
    
    
}

- (void)uploadRecordingFile {
    NSString *isRecording = [[NSUserDefaults standardUserDefaults] objectForKey:@"SOUNDRECORDINGSWITCH"];
    if ([isRecording isEqualToString:@"1"]) {
        //是否开启录音  由后台控制
        [[AgoraManager shareManager].rtcEngineKit stopAudioRecording];
//        [CacheManager recorderPCMtoMP3WithFileName:self.beginTime success:^{
//            [self uploadRecordToTXY];
//        }];
        [self uploadRecordToTXY];
    }
}

// 上传录音文件：只走 R2 预签名直传，失败不回退
- (void)uploadRecordToTXY {
    if (_recordingPath.length == 0 || _recordingPath == nil) {
        return;
    }
    __weak typeof(self) weakSelf = self;
    [YLR2Uploader uploadFileAtPath:_recordingPath fileType:@"audio" success:^(NSString *fileUrl) {
        [weakSelf uploadRecordWithUrl:fileUrl];
    } failure:^(NSString *message) {
        NSLog(@"R2 录音上传失败: %@", message);
    }];
}

- (void)uploadRecordWithUrl:(NSString *)recordUrl {
    [YLNetworkInterface saveSounRecordingWithTime:_beginTime otherId:[NSString stringWithFormat:@"%ld", (long)_otherId] path:recordUrl success:^{
        [CacheManager recorderDeleteFileWithName:self.beginTime];//上传成功之后 删掉 录音文件
    }];
}

- (void)answerVoice:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    // 接听
    [self loadTime];
}

- (void)closeVolumeButtonClick:(UIButton *)sender {
    // 静音
    sender.selected = !sender.selected;
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        [[YLZegoRTC shared] muteLocalAudio:sender.selected];
    } else {
        [[AgoraManager shareManager] muteLocalAudioStream:sender.selected];
    }
}

- (void)maxVolumeButtonClick:(UIButton *)sender {
    // 扩音
    sender.selected = !sender.selected;
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        [[YLZegoRTC shared] setSpeaker:sender.selected];
    } else {
        [[AgoraManager shareManager].rtcEngineKit setEnableSpeakerphone:sender.selected];
    }
}

#pragma mark - subViews
- (void)setSubViews {
    
    self.view.backgroundColor = [UIColor blackColor];
    
    _headImageView = [[UIImageView alloc] initWithFrame:CGRectMake((App_Frame_Width-100)/2, 100, 100, 100)];
    _headImageView.layer.masksToBounds = YES;
    _headImageView.layer.cornerRadius = 50.0f;
    _headImageView.layer.borderColor = [UIColor whiteColor].CGColor;
    _headImageView.layer.borderWidth = 2.0f;
    [self.view addSubview:_headImageView];
    
    _nameLabel = [UIManager initWithLabel:CGRectMake(0, CGRectGetMaxY(_headImageView.frame)+10, App_Frame_Width, 40) text:@"昵称" font:17.0 textColor:UIColor.whiteColor];
    [self.view addSubview:_nameLabel];
    
    _descLabel = [UIManager initWithLabel:CGRectMake(0, CGRectGetMaxY(_nameLabel.frame)-10, App_Frame_Width, 20) text:@"" font:14.0f textColor:[UIColor whiteColor]];
    [self.view addSubview:_descLabel];
    
    _connectLabel = [UIManager initWithLabel:CGRectMake(0, APP_Frame_Height-140-SafeAreaBottomHeight, App_Frame_Width, 25) text:@"" font:16 textColor:UIColor.whiteColor];
    _connectLabel.hidden = YES;
    [self.view addSubview:_connectLabel];
    
    _timeLabel = [UIManager initWithLabel:CGRectMake(0, CGRectGetMaxY(_connectLabel.frame)+5, App_Frame_Width, 20) text:@"00:00" font:16 textColor:UIColor.whiteColor];
    _timeLabel.hidden = YES;
    [self.view addSubview:_timeLabel];
    
    _hangupBtn = [UIManager initWithButton:CGRectMake(30, CGRectGetMaxY(_timeLabel.frame)+20, 70, 90) text:@"挂断" font:15 textColor:UIColor.whiteColor normalImg:@"voice_hangup" highImg:nil selectedImg:nil];
    [_hangupBtn setImagePosition:2 spacing:6];
    [_hangupBtn addTarget:self action:@selector(hangupButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_hangupBtn];
    
    _tipLabel = [UIManager initWithLabel:CGRectMake(0, _hangupBtn.y-50, App_Frame_Width, 30) text:@"您正在发起语音..." font:14.0 textColor:UIColor.whiteColor];
    [self.view addSubview:_tipLabel];
    
    _answerBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-100, CGRectGetMaxY(_timeLabel.frame)+20, 70, 90) text:@"接听" font:15 textColor:UIColor.whiteColor normalImg:@"voice_answer" highImg:nil selectedImg:nil];
    [_answerBtn setImagePosition:2 spacing:6];
    _answerBtn.hidden = YES;
    [_answerBtn addTarget:self action:@selector(answerVoice:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_answerBtn];
    
//    _timeLabel.y = APP_Frame_Height-400;
    _timeLabel.y = APP_Frame_Height-380;
    if (IPHONE_X) {
        _timeLabel.y = APP_Frame_Height-420;
    }
    
    [self setImageAndName];
    
    [self.view addSubview:self.voiceActionView];
    _voiceActionView.hidden = YES;
}

- (void)setImageAndName {
    if (self.userInfo) {
        [self.bgImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", _userInfo[@"handImg"]]]];
        [self.headImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", _userInfo[@"handImg"]]] placeholderImage:[UIImage imageNamed:@"default"]];
        self.nameLabel.text = _userInfo[@"nickName"];
        NSString *desc = _userInfo[@"t_autograph"];
        if ([desc isKindOfClass:[NSNull class]]) {
            self.descLabel.text = @"";
        } else {
            self.descLabel.text = desc;
        }
        NSInteger nFollow = [_userInfo[@"isFollow"] integerValue];
        self.voiceActionView.followBtn.selected = nFollow;
    } else {
        self.headImageView.backgroundColor = UIColor.whiteColor;
    }
}

- (void)receiveMessage:(NSNotification *)notification {
    
    NSMutableArray *array = [[notification userInfo] objectForKey:@"receive_msg_info_key"];
    TIMMessage *msg = array.firstObject;
    
    //判断是否是当前页面的用户发来的消息
    NSInteger msgUserId = [msg.sender integerValue];
    if (msgUserId == _otherId + 10000) {
        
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
                    [self brushGift:self.headImageView.image giftImage:image name:self.nameLabel.text giftName:[NSString stringWithFormat:@"1个%@",dic[@"gift_name"]] userId:dic[@"gift_id"]];
                    [giftImageView removeFromSuperview];
                }];
                [self playGiftAnimation:dic[@"gift_gif_url"]];
            }
            
            
        } else {
            //更新消息
            
        }
    }
    
}

#pragma mark - dealloc
- (void)dealloc {
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (VoiceActionView *)voiceActionView {
    if (!_voiceActionView) {
        _voiceActionView = [[VoiceActionView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-350-(SafeAreaBottomHeight-49), App_Frame_Width, 200)];
        _voiceActionView.delegate = self;
    }
    return _voiceActionView;
}

- (void)leaveVoiceMedia {
    if ([[YLZegoSession shared] roomUsesZego:self.roomId]) {
        if ([YLZegoRTC shared].delegate == (id<YLZegoRTCDelegate>)self) {
            [YLZegoRTC shared].delegate = nil;
        }
        [[YLZegoRTC shared] leaveRoom];
    } else {
        [[AgoraManager shareManager] leaveChannel];
    }
}

// Zego 进房成功或对端流到达后，切到接通界面并开始计时。Agora 仍走 didJoinedOfUid。
- (void)handleVoiceConnected {
    if (self.voiceType == VoiceTypeConnect) {
        return;
    }
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
        _matchTimer = nil;
    }
    [[YLAudioPlay shareInstance] callEndPlay];
    [[YLAudioPlay shareInstance] stopDisplayLink];

    self.voiceType = VoiceTypeConnect;
    [self changedVoiceType];
    [self startTimer];

    NSString *isRecording = [[NSUserDefaults standardUserDefaults] objectForKey:@"SOUNDRECORDINGSWITCH"];
    if ([isRecording isEqualToString:@"1"] && ![[YLZegoSession shared] roomUsesZego:self.roomId]) {
        self.beginTime = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970]];
        self.recordingPath = [CacheManager recorderPathWithFileName:self.beginTime];
        [[AgoraManager shareManager].rtcEngineKit startAudioRecording:self.recordingPath quality:AgoraAudioRecordingQualityMedium];
    }

    _voiceActionView.hidden = NO;
}

#pragma mark - agora
- (void)joinChannelIsCallOther:(BOOL)isCallOther {
    if ([[YLZegoSession shared] roomUsesZego:_roomId]) {
        int peerId = (int)_otherId;
        __weak typeof(self) weakSelf = self;
        [YLZegoRTC shared].delegate = self;
        [[YLZegoRTC shared] joinRoom:_roomId peerId:peerId isVideo:NO localView:nil remoteView:nil success:^{
            [[YLZegoRTC shared] setSpeaker:YES];
            [weakSelf handleVoiceConnected];
        } fail:^(NSString *message) {
            [SVProgressHUD showInfoWithStatus:message];
            [weakSelf leaveVoiceMedia];
            [weakSelf dismissViewControllerAnimated:YES completion:nil];
        }];
        return;
    }
    [[AgoraManager shareManager] joinChannelWithRoomId:_roomId addDelegate:self isVideo:NO success:^{
        if (isCallOther) {
            [[AgoraManager shareManager].rtcEngineKit setDefaultAudioRouteToSpeakerphone:YES];
            [[AgoraManager shareManager].rtcEngineKit setEnableSpeakerphone:YES];
            NSString *soundPath = [[NSBundle mainBundle] pathForResource:@"voice_call" ofType:@"mp3"];
            [[AgoraManager shareManager].rtcEngineKit startAudioMixing:soundPath loopback:YES replace:YES cycle:-1];
        }
        } fail:^{
            [SVProgressHUD showInfoWithStatus:@"登录房间失败"];
            [self leaveVoiceMedia];
            [self dismissViewControllerAnimated:YES completion:nil];
        }];
}

#pragma mark - AgoraRtcEngineDelegate
- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine didJoinedOfUid:(NSUInteger)uid elapsed:(NSInteger)elapsed {
    if (self.voiceType == VoiceTypeCallOther) {
        if (uid == [YLUserDefault userDefault].t_id) {
            return;
        }
    }
    
    [engine setDefaultAudioRouteToSpeakerphone:NO];
    [engine setEnableSpeakerphone:NO];
    [engine stopAudioMixing];
    [self handleVoiceConnected];
}

- (void)rtcEngine:(AgoraRtcEngineKit * _Nonnull)engine didOfflineOfUid:(NSUInteger)uid reason:(AgoraUserOfflineReason)reason {
    if (uid == self.otherId) {
        [SVProgressHUD showInfoWithStatus:@"对方已挂断"];
        [self hangupVoice];
    }
}

- (void)zegoRemoteUserJoined:(NSString *)userId {
    if (userId.intValue == [YLUserDefault userDefault].t_id) {
        return;
    }
    [self handleVoiceConnected];
}

- (void)zegoRemoteUserLeft:(NSString *)userId {
    if (userId.intValue != (int)self.otherId) {
        return;
    }
    [SVProgressHUD showInfoWithStatus:@"对方已挂断"];
    [self hangupVoice];
}

- (void)zegoCallFailed:(NSString *)message {
    [SVProgressHUD showInfoWithStatus:message];
}

- (void)rtcEngine:(AgoraRtcEngineKit *)engine didAudioRouteChanged:(AgoraAudioOutputRouting)routing {
    NSLog(@"音频输出———————————声音输出改变：%lu", (unsigned long)routing); //erji   3-4扬声器  5蓝牙
}

- (void)rtcEngineConnectionDidLost:(AgoraRtcEngineKit * _Nonnull)engine {
    [SVProgressHUD showInfoWithStatus:@"agora连接超时"];
}

@end

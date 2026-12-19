//
//  AnchorMatchingViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/2/18.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "AnchorMatchingViewController.h"
#import "UserMatchingLivingView.h"
#import "AnchorMatchingLivingTempView.h"
#import "YLTapGesture.h"
#import "UIAlertCon+Extension.h"
#import "YLValidExtension.h"
#import "ZYGiftRedEnvep.h"
#import "YLJsonExtension.h"
#import "GiftModel.h"
#import "YLBrushGigft.h"
#import "YLAudioPlay.h"
#import "AnchorMatchingAllTimeView.h"
#import "SVGAParser.h"
#import "SVGAPlayer.h"

#import "BanRecordingManager.h"

@interface AnchorMatchingViewController ()
<
SVGAPlayerDelegate
>

//接通视频试图
@property (nonatomic, strong) UserMatchingLivingView    *liveView;
//对方关闭了摄像头
@property (nonatomic, strong) AnchorMatchingLivingTempView *livingTempView;
//主播速配时长统计
@property (nonatomic, strong) AnchorMatchingAllTimeView    *matchingAllTimeView;
//主窗口
@property (nonatomic, strong) UIImageView   *windowBigImageView;
//匹配按钮
@property (nonatomic, strong) UIButton      *matchingBtn;
//取消按钮
@property (nonatomic, strong) UIButton      *cancelBtn;
//麦克风按钮
@property (nonatomic, strong) UIButton      *voiceBtn;
//美颜按钮
@property (nonatomic, strong) UIButton      *beautyBtn;
//切换摄像头按钮
@property (nonatomic, strong) UIButton      *videoChangeBtn;
//时间lb
@property (nonatomic, strong) UILabel       *timeLb;
//系统消息
@property (nonatomic, strong) UILabel       *socketMsgLb;
//计时数
@property (nonatomic, assign) NSUInteger    timeCount;
//计时器
@property (nonatomic, strong) dispatch_source_t matchTimer;
//系统消息显示时间计时器
@property (nonatomic, strong) dispatch_source_t systemMsgShowTimer;
//切换大小画面标识
@property (nonatomic, assign) BOOL          isChangedViewTemp;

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

@implementation AnchorMatchingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self initWithVideoWindow];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self initWithTiLive];
    
    //金币耗尽，系统挂断
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(clickedLivingViewEndBtn) name:@"videoIsOnHangupNoti" object:nil];
    //键盘通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardHide:) name:UIKeyboardWillHideNotification object:nil];
    //主播速配系统通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(showSystemMsg:) name:@"AnchorMatchingSystemMsgNotification" object:nil];
    //视频接通后的系统消息通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(addSystemMsg:) name:@"ChatLivingSystemMsgNotification" object:nil];
    
    //收到新消息的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
    
    [[BanRecordingManager shareManager] addBanScreenRecordingNotification];
}


- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [SVProgressHUD dismiss];
    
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
    
    //计时
    [self.view addSubview:self.timeLb];
    [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-109);
        make.centerX.equalTo(self.view.mas_centerX);
        make.size.mas_equalTo(CGSizeMake(300, 20));
    }];
    
    //开始速配
    self.matchingBtn = [UIManager initWithButton:CGRectZero text:@"开始速配" font:15.0f textColor:[UIColor whiteColor] normalImg:nil highImg:nil selectedImg:nil];
    [_matchingBtn setTitle:@"结束速配" forState:UIControlStateSelected];
    [_matchingBtn addTarget:self action:@selector(clickedMatchBtn) forControlEvents:UIControlEventTouchUpInside];
    _matchingBtn.backgroundColor = XZRGB(0xAE4FFD);
    _matchingBtn.layer.cornerRadius = 22.5f;
    [self.view addSubview:_matchingBtn];
    
    [_matchingBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-49);
        make.centerX.equalTo(self.view.mas_centerX);
        make.size.mas_equalTo(CGSizeMake(300, 45));
    }];
    
    //麦克风
    self.voiceBtn = [UIManager initWithButton:CGRectZero text:nil font:15.0f textColor:[UIColor whiteColor] normalImg:@"Matching_voice_close" highImg:nil selectedImg:@"Matching_voice_open"];
    [_voiceBtn addTarget:self action:@selector(clickedVoiceBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_voiceBtn];
    
    [_voiceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-130);
        make.centerX.equalTo(self.view.mas_centerX).offset(-100);
        make.size.mas_equalTo(CGSizeMake(60, 60));
    }];
    
    //系统消息
    [self.view addSubview:self.socketMsgLb];
    _socketMsgLb.hidden = YES;
    
    
    //美颜
//    self.beautyBtn = [UIManager initWithButton:CGRectZero text:nil font:15.0f textColor:[UIColor whiteColor] normalImg:@"Matching_video_meiyan" highImg:nil selectedImg:nil];
//    [_beautyBtn addTarget:self action:@selector(clickedBeautyBtn) forControlEvents:UIControlEventTouchUpInside];
//    [self.view addSubview:_beautyBtn];
//
//    [_beautyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.bottom.equalTo(self.view).offset(-130);
//        make.centerX.equalTo(self.view.mas_centerX);
//        make.size.mas_equalTo(CGSizeMake(60, 60));
//    }];
    
    //切换摄像头
    self.videoChangeBtn = [UIManager initWithButton:CGRectZero text:nil font:15.0f textColor:[UIColor whiteColor] normalImg:@"Matching_video_change" highImg:nil selectedImg:nil];
    [_videoChangeBtn addTarget:self action:@selector(clickedLivingViewChangeBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_videoChangeBtn];
    
    [_videoChangeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-130);
        make.centerX.equalTo(self.view.mas_centerX).offset(100);
        make.size.mas_equalTo(CGSizeMake(60, 60));
    }];
    
    //取消
    self.cancelBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-60, SafeAreaTopHeight-44, 60, 60) text:nil font:15.0f textColor:[UIColor whiteColor] normalImg:@"Matching_cancel" highImg:nil selectedImg:nil];
    [_cancelBtn addTarget:self action:@selector(clickedCancelBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_cancelBtn];
    
    //时间长
    [self.view addSubview:self.matchingAllTimeView];
    _matchingAllTimeView.hidden = YES;
    
    //添加操作事件
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewChangeBtn) view:self.liveView.userMatchingLivingActionView.changeBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewEndBtn) view:_liveView.userMatchingLivingActionView.endBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewGiftBtn) view:_liveView.userMatchingLivingActionView.giftBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewVoiceBtn) view:_liveView.userMatchingLivingActionView.voiceBtn];
    [YLTapGesture addTaget:self sel:@selector(clickedLivingViewMsgBtn) view:_liveView.userMatchingLivingActionView.msgBtn];
    [YLTapGesture tapGestureTarget:self sel:@selector(clickedLivingViewSmallBlackView) view:_liveView.smallRightTopVideoBlackView];
    
}

- (void)initWithTiLive {
}

- (void)initWithVideoWindow {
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
    
    [self.view addSubview:self.windowBigImageView];
    
    [self setupUI];
    
    [self getDataWithAnthorMatchingTime];
}

- (void)showSystemMsg:(NSNotification *)notification {
    
    NSString *strMsg  = notification.object;
    CGFloat height = [SLHelper labelHeight:strMsg font:PingFangSCFont(15.0f) labelWidth:300]+14;
    [_socketMsgLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-200);
        make.left.equalTo(self.view).offset(15);
        make.size.mas_equalTo(CGSizeMake(300, height));
    }];
    _socketMsgLb.text = strMsg;
    _socketMsgLb.hidden = NO;
    [self startSystemMsgShowTimer];
}

- (void)addSystemMsg:(NSNotification *)notification {
    NSString *strMsg  = notification.object;
    [_liveView chatLivingMsgListData:strMsg isSelf:NO isSystemMsg:YES];
}

#pragma mark -- Net
- (void)getDataWithAnthorMatchingTime {
    WEAKSELF
    [YLNetworkInterface getMatchingTime:[YLUserDefault userDefault].t_id block:^(NSDictionary *dic) {
        if (dic) {
            weakSelf.matchingAllTimeView.hidden = NO;
            NSDictionary *info = dic[@"m_object"];
            weakSelf.matchingAllTimeView.todayTimeLb.text = [NSString stringWithFormat:@"今日：%@",info[@"dayTime"]];
            weakSelf.matchingAllTimeView.monthTimeLb.text = [NSString stringWithFormat:@"本月：%@",info[@"monthTime"]];
        }
    }];
}

- (void)loginTTTCloud:(BOOL)isPush {
}

- (void)getDataWithUser:(NSInteger)uid {
    WEAKSELF
    //lsl update start
    [YLNetworkInterface getUserInfoByIdUser:uid block:^(personalCenterHandle *handle) {
        PersonalDataHandle *dataHandle = [PersonalDataHandle new];
        
        dataHandle.t_nickName = handle.nickName;
        dataHandle.t_handImg = handle.handImg;
        dataHandle.t_cover_img = handle.t_cover_img;
        dataHandle.t_addres_url = handle.t_addres_url;
        dataHandle.t_video_img = handle.t_cover_img;
        
        weakSelf.liveView.personHandle = dataHandle;
        
    }];
    //lsl update end
}

- (void)startMatching {
    WEAKSELF
    [SVProgressHUD showWithStatus:@"正在开启..."];
    [YLNetworkInterface startMatchWithRoomId:_roomId userId:[YLUserDefault userDefault].t_id block:^(BOOL isSuccess) {
        if (isSuccess) {
            weakSelf.matchingBtn.selected = YES;
            [weakSelf startGCDTimer:NO];
            
        }
    }];
}

- (void)endMatching:(BOOL)isCancel {
    WEAKSELF
    [YLNetworkInterface endMatchWithUserId:[YLUserDefault userDefault].t_id block:^(BOOL isSuccess) {
        if (isSuccess) {
            [weakSelf cancelAllStatus];
            if (isCancel) {
                [YLNetworkInterface breakLinkRoomId:(int)weakSelf.roomId];
                [weakSelf dismissViewControllerAnimated:YES completion:^{
                }];
            }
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
- (void)clickedBeautyBtn {
}

- (void)clickedMatchBtn {
    if (_matchingBtn.selected) {
        if (_matchTimer) {
            dispatch_source_cancel(_matchTimer);
            _matchTimer = nil;
        }
        if (_systemMsgShowTimer) {
            dispatch_source_cancel(_systemMsgShowTimer);
            _systemMsgShowTimer = nil;
        }
        [self endMatching:YES];
    } else {
        WEAKSELF
        [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:@"您好，开始速配后，您的视频将公开给所有用户。严禁出现低俗、引诱、色情、暴力、政治等内容，违者将进行封号处理！严重者，我们将向有关部门举报！" alertControllerSheetActionTitles:nil alertControllerSureActionTitle:@"确定" alertControllerCancelActionTitle:@"取消" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{
            
            //登录三体云，开始推流
            [weakSelf loginTTTCloud:YES];
            
        } alertControllerAlertCancelActionBlock:nil];
    }
}

- (void)clickedCancelBtn {
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
        _matchTimer = nil;
    }
    if (_systemMsgShowTimer) {
        dispatch_source_cancel(_systemMsgShowTimer);
        _systemMsgShowTimer = nil;
    }
    if (_timeCount > 0) {
        [self endMatching:YES];
    } else {
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }
}

- (void)clickedVoiceBtn {
    _voiceBtn.selected = !_voiceBtn.selected;
}

- (void)clickedLivingViewChangeBtn {
}

- (void)clickedLivingViewEndBtn {
    //提示音
    [[YLAudioPlay shareInstance] callEndPlay];
    [YLNetworkInterface breakLinkRoomId:(int)_roomId];
    
    [YLUserDefault saveConnet:NO];
    
    if (_matchTimer) {
        dispatch_source_cancel(_matchTimer);
    }
    if (_systemMsgShowTimer) {
        dispatch_source_cancel(_systemMsgShowTimer);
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
            
        }
    }];
}
     


- (void)clickedLivingViewSmallBlackView {
    //切换画面
    if (!_isChangedViewTemp) {
        //切换为主播大图，用户小图
        self.locationVideoImageView = _liveView.fullVideoImageView;
    } else {
        //切换为用户大图，主播小图
        self.locationVideoImageView = _liveView.smallRightTopVideoImageView;
    }
    _isChangedViewTemp = !_isChangedViewTemp;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.view endEditing:YES];
    _liveView.msgListVC.view.hidden = !_liveView.msgListVC.view.hidden;
}

- (void)brushGift:(UIImage *)headImage giftImage:(UIImage *)giftImage name:(NSString *)name giftName:(NSString *)giftName userId:(NSString *)userId {
    GiftModel *model = [[YLBrushGigft sharedInstance] modelHeadImage:headImage name:name giftName:giftName gifImage:giftImage];
    [[YLBrushGigft sharedInstance] brushUserId:userId model:model view:[UIApplication sharedApplication].keyWindow];
}

- (void)cancelAllStatus {

    _timeCount = 0;
    _timeLb.text = @"00:00:00";
    
}

- (void)startGCDTimer:(BOOL)isLiving {
    WEAKSELF
    _timeCount = 0;
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.matchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_matchTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_matchTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.timeCount++;
            NSString *time = [NSString stringWithFormat:@"%lu",(unsigned long)weakSelf.timeCount];
            if (isLiving) {
                weakSelf.liveView.userMatchingLivingActionView.timeLb.text = [SLHelper getHHMMSSFromSS:time];
            } else {
                weakSelf.timeLb.text = [SLHelper getHHMMSSFromSS:time];
            }
            
        });
    });
    dispatch_resume(_matchTimer);
}

- (void)startSystemMsgShowTimer {
    WEAKSELF
    __block NSInteger showTime = 10;
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.systemMsgShowTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(_systemMsgShowTimer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(_systemMsgShowTimer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (showTime == 0) {
                weakSelf.socketMsgLb.hidden = YES;
                if (weakSelf.systemMsgShowTimer) {
                    dispatch_source_cancel(weakSelf.systemMsgShowTimer);
                }
            }
            showTime --;
        });
    });
    dispatch_resume(_systemMsgShowTimer);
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
        self.windowBigImageView.image = image;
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
                    [self brushGift:self.liveView.anchorMatchingLivingPersonView.iconImageView.image giftImage:image name:self.liveView.anchorMatchingLivingPersonView.nickNameLb.text giftName:[NSString stringWithFormat:@"1个%@",dic[@"gift_name"]] userId:dic[@"gift_id"]];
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




#pragma mark -- Lazy Loding
- (UILabel *)timeLb {
    if (!_timeLb) {
        _timeLb = [UIManager initWithLabel:CGRectZero text:@"00:00:00" font:15.0f textColor:[UIColor whiteColor]];
    }
    return _timeLb;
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

- (AnchorMatchingAllTimeView *)matchingAllTimeView {
    if (!_matchingAllTimeView) {
        _matchingAllTimeView = [[AnchorMatchingAllTimeView alloc] initWithFrame:CGRectMake(0, 0, 190, 124)];
    }
    return _matchingAllTimeView;
}

- (UILabel *)socketMsgLb {
    if (!_socketMsgLb) {
        _socketMsgLb = [UIManager initWithLabel:CGRectZero text:@"  系统提示：绿色直播！  " font:15.0f textColor:XZRGB(0xf9fb44)];
        _socketMsgLb.numberOfLines = 0;
        _socketMsgLb.textAlignment = NSTextAlignmentLeft;
        _socketMsgLb.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.3];
        _socketMsgLb.clipsToBounds = YES;
        _socketMsgLb.layer.cornerRadius = 5;
    }
    return _socketMsgLb;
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

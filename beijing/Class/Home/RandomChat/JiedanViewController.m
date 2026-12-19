//
//  JiedanViewController.m
//  beijing
//
//  Created by 黎 涛 on 2019/10/24.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "JiedanViewController.h"
#import "ChatLiveManager.h"
#import "VoiceManager.h"
#import "LXTAlertView.h"
#import "YLInsufficientManager.h"
#import "YLRechargeVipController.h"
#import "VIPRechargeViewController.h"

typedef enum
{
    AutoCallTypeVideo = 3,//视频
    AutoCallTypeVoice = 4,//语音
    AutoCallTypeVideoUser = 5,//视频  用户呼主播
    AutoCallTypeVoiceUser = 6,//语音  用户呼主播
}AutoCallType;
@interface JiedanViewController ()

//@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UIButton *callBtn;
@property (nonatomic, assign) int totleSec;
@property (nonatomic, strong) dispatch_source_t timer;
@property (nonatomic, assign) BOOL isAutoCall;
@property (nonatomic, strong) UIButton *videoBtn;
@property (nonatomic, strong) UIButton *voiceBtn;
@property (nonatomic, assign) AutoCallType callType;
@property (nonatomic, strong) UIImageView *bgImageView;
@property (nonatomic, assign) NSInteger imageIndex;
@property (nonatomic, strong) NSArray *anchorImageArray;
@property (nonatomic, strong) UIImageView *placeHolderImage;

@end

@implementation JiedanViewController

#pragma mark - VC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    _isAutoCall = YES;
    if ([YLUserDefault userDefault].t_role == 1) {
        _callType = AutoCallTypeVideo;
    } else {
        _callType = AutoCallTypeVideoUser;
    }
    
    [self setSubViews];
    [self addNot];
    
    if ([YLUserDefault userDefault].t_sex == 1) {
        _imageIndex = 0;
        [self getAnchorCoverImageIsFirst:YES];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    _isAutoCall = YES;
    
    if ([YLUserDefault userDefault].t_sex == 1) {
        _imageIndex = 0;
        [self getAnchorCoverImageIsFirst:NO];
        [self changeBGImageView];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    _isAutoCall = NO;
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(changeBGImageView) object:nil];
}

#pragma mark - not
- (void)addNot {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(hangupCall) name:@"REVIEVEENDVIDEO" object:nil]; //挂断之后  开始倒计时  3分钟后一键匹配
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(hangupCall) name:@"REVIEVEENDVOICE" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopAutoCall) name:@"STOPAUTOCALL" object:nil]; //进入后台关闭自动呼叫
}

- (void)hangupCall {
    if ([YLUserDefault userDefault].t_role == 1) {
        [self resumeTimer];
    } else {
        [self setButtonCanClick];
    }
}

- (void)stopAutoCall {
    _isAutoCall = NO;
}

#pragma mark - UI
- (void)setSubViews {
    UILabel *titleLabel = [UIManager initWithLabel:CGRectMake(0, SafeAreaTopHeight-44, 100, 44) text:@"随机聊" font:20 textColor:UIColor.blackColor];
    titleLabel.font = [UIFont boldSystemFontOfSize:20];
    [self.view addSubview:titleLabel];
    
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(40, SafeAreaTopHeight-4, 20, 4)];
    line.backgroundColor = XZRGB(0xAE4FFD);
    line.layer.masksToBounds = YES;
    line.layer.cornerRadius = 2;
    [self.view addSubview:line];
    
    _videoBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width/2-75, SafeAreaTopHeight, 75, 26) text:@"视频" font:18 textColor:UIColor.whiteColor normalImg:nil highImg:nil selectedImg:nil];
    _videoBtn.tag = 1000;
    _videoBtn.backgroundColor = XZRGB(0xAE4FFD);
    _videoBtn.layer.masksToBounds = YES;
    _videoBtn.layer.cornerRadius = 13;
    [_videoBtn addTarget:self action:@selector(buttonTypeChanged:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_videoBtn];
    
    _voiceBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width/2, SafeAreaTopHeight, 75, 26) text:@"语音" font:16 textColor:UIColor.blackColor normalImg:nil highImg:nil selectedImg:nil];
    _voiceBtn.tag = 1001;
    _voiceBtn.backgroundColor = UIColor.whiteColor;
    _voiceBtn.layer.masksToBounds = YES;
    _voiceBtn.layer.cornerRadius = 13;
    [_voiceBtn addTarget:self action:@selector(buttonTypeChanged:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_voiceBtn];
    
    _bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(20, SafeAreaTopHeight+40, App_Frame_Width-40, APP_Frame_Height-SafeAreaTopHeight-SafeAreaBottomHeight-75)];
    if ([YLUserDefault userDefault].t_sex == 1) {
        _bgImageView.image = [UIImage imageNamed:@"autocall_boy_bg"];
    } else {
        _bgImageView.image = [UIImage imageNamed:@"autocall_boy_bg"];

        UILabel *tipL = [UIManager initWithLabel:CGRectMake(0, _bgImageView.height-130, _bgImageView.width, 30) text:@"点击按钮，自动呼叫在线用户..." font:14 textColor:UIColor.whiteColor];
        [_bgImageView addSubview:tipL];
    }
    _bgImageView.contentMode = UIViewContentModeScaleAspectFill;
    _bgImageView.layer.masksToBounds = YES;
    _bgImageView.layer.cornerRadius = 8;
    _bgImageView.userInteractionEnabled = YES;
    [self.view addSubview:_bgImageView];
    
    _callBtn = [UIManager initWithButton:CGRectMake((_bgImageView.width-100)/2, _bgImageView.height-70, 100, 37) text:@"一键匹配" font:16 textColor:UIColor.whiteColor normalBackGroudImg:@"autocall_btn_bg" highBackGroudImg:nil selectedBackGroudImg:nil];
    [_callBtn addTarget:self action:@selector(autoCall:) forControlEvents:UIControlEventTouchUpInside];
    [_bgImageView addSubview:_callBtn];
    
    _placeHolderImage = [[UIImageView alloc] init];
}

#pragma mark - timer
- (void)loadTimer {
    self.totleSec = 181;
    dispatch_queue_t queue = dispatch_get_main_queue();
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_time_t start = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0*NSEC_PER_SEC));
    uint64_t interval = (uint64_t)(1.0*NSEC_PER_SEC);
    dispatch_source_set_timer(_timer, start, interval, 0);
    WEAKSELF;
    dispatch_source_set_event_handler(_timer, ^{
        [weakSelf timerAction];
    });
    dispatch_resume(_timer);
}

- (void)resumeTimer {
    // 开始执行定时器
//    if (_timer) {
//        dispatch_resume(_timer);
//    } else {
//        [self loadTimer];
//    }
    
    [self stopTimer];
    [self loadTimer];
    
    [self buttonUnClick];
}

- (void)stopTimer {
    // 停止定时器
    if (_timer) {
        dispatch_cancel(_timer);
        _timer = nil;
    }
}

- (void)timerAction {
    self.totleSec --;
    if (self.totleSec > 0) {
        int min = self.totleSec/60;
        int sec = self.totleSec%60;
        if (sec < 10) {
            NSString *string = [NSString stringWithFormat:@"0%d:0%d", min, sec];
            [_callBtn setTitle:string forState:0];
        } else {
            NSString *string = [NSString stringWithFormat:@"0%d:%d", min, sec];
            [_callBtn setTitle:string forState:0];
        }
        [_callBtn setTitleColor:UIColor.grayColor forState:0];
    } else {
        [self stopTimer];
        if (_isAutoCall == YES) {
            [self getVipUserId];
        } else {
            [self setButtonCanClick];
        }
    }
}

#pragma mark - net
- (void)getAnchorCoverImageIsFirst:(BOOL)isFirst {
    [YLNetworkInterface getAnoCoverImgSuccess:^(NSArray *imageArray) {
        self.anchorImageArray = imageArray;
        if (isFirst == YES) {
            [self changeBGImageView];
        }
    }];
}

- (void)getVipUserId {
    [self setButtonCalling];
    [SVProgressHUD show];
    [YLNetworkInterface getVIPUserInfoWithType:(int)_callType success:^(NSInteger userId) {
        if (userId == -1) {
            NSLog(@"倒计时。。。重新匹配人");
            if ([YLUserDefault userDefault].t_role == 1) {
                [self resumeTimer];
            } else {
                [self setButtonCanClick];
            }
        } else if (userId == -4) {
            //余额不足
            [self checkLabelText];
            [SVProgressHUD dismiss];
            [[YLInsufficientManager shareInstance] insufficientShow];
        } else {
            if (self.callType == AutoCallTypeVideo || self.callType == AutoCallTypeVideoUser) {
                [self clickedVideoWithId:(int)userId];
            } else {
                [self callOtherVoiceWithId:userId];
            }
        }
    }];
    WEAKSELF;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(30 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf checkLabelText];
    });
    
}

- (void)checkLabelText {
    if ([_callBtn.titleLabel.text isEqualToString:@"一键匹配中..."]) {
        [self setButtonCanClick];
    }
}


#pragma mark - func
- (void)changeBGImageView {
    if (_anchorImageArray.count == 0) {
        _bgImageView.image = [UIImage imageNamed:@"autocall_boy_bg"];
        return;
    }
    NSInteger num = _anchorImageArray.count;
//    NSInteger imageIndex = arc4random() % (num);
    if (_anchorImageArray.count > _imageIndex) {
        NSDictionary *imgDic = _anchorImageArray[_imageIndex];
        [self.placeHolderImage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@", imgDic[@"t_cover_img"]]] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
            
            self.bgImageView.image = image;
            self.bgImageView.alpha = 0.1;
            [UIView animateWithDuration:0.5 animations:^{
                self.bgImageView.alpha = 1;
            }];
            
            self.imageIndex ++;
            if (self.imageIndex == num) {
                self.imageIndex = 0;
            }
            if (error) {
                NSLog(@"___error:%@", error);
                self.bgImageView.image = [UIImage imageNamed:@"autocall_boy_bg"];
                [self changeBGImageView];
            } else {
                [self performSelector:@selector(changeBGImageView) withObject:nil afterDelay:3];
            }
        }];
    } else {
        _imageIndex = 0;
        [self changeBGImageView];
    }
}

- (void)buttonTypeChanged:(UIButton *)sender {
    if (sender.tag == 1000) {
        if ([YLUserDefault userDefault].t_role == 1) {
            _callType = AutoCallTypeVideo;
        } else {
            _callType = AutoCallTypeVideoUser;
        }
        _videoBtn.backgroundColor = XZRGB(0xAE4FFD);
        _videoBtn.titleLabel.font = [UIFont systemFontOfSize:18];
        [_videoBtn setTitleColor:UIColor.whiteColor forState:0];
        _voiceBtn.backgroundColor = UIColor.whiteColor;
        _voiceBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [_voiceBtn setTitleColor:UIColor.blackColor forState:0];
    } else {
        if ([YLUserDefault userDefault].t_role == 1) {
            _callType = AutoCallTypeVoice;
        } else {
            _callType = AutoCallTypeVoiceUser;
        }
        _videoBtn.backgroundColor = UIColor.whiteColor;
        _videoBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [_videoBtn setTitleColor:UIColor.blackColor forState:0];
        _voiceBtn.backgroundColor = XZRGB(0xAE4FFD);
        _voiceBtn.titleLabel.font = [UIFont systemFontOfSize:18];
        [_voiceBtn setTitleColor:UIColor.whiteColor forState:0];
    }
}

- (void)autoCall:(UIButton *)sender {
    if ([YLUserDefault userDefault].t_sex == 0 && [YLUserDefault userDefault].t_role != 1) {
        [SVProgressHUD showInfoWithStatus:@"认证主播才能使用该功能"];
        return;
    }
    if ([YLUserDefault userDefault].t_role != 1 && [YLUserDefault userDefault].t_is_vip != 0 && [YLUserDefault userDefault].t_is_svip != 0) {
        [LXTAlertView videoVIPAlert];
        return;
    }
    _isAutoCall = YES;
    [self getVipUserId];
}

- (void)setButtonCanClick {
    _callBtn.enabled = YES;
    [_callBtn setTitle:@"一键匹配" forState:0];
    [_callBtn setTitleColor:UIColor.whiteColor forState:0];
}

- (void)setButtonCalling {
    _callBtn.enabled = NO;
    [_callBtn setTitle:@"一键匹配中..." forState:0];
    [_callBtn setTitleColor:UIColor.whiteColor forState:0];
}

- (void)buttonUnClick {
    _callBtn.enabled = NO;
    [_callBtn setTitle:@"03:00" forState:0];
    [_callBtn setTitleColor:UIColor.grayColor forState:0];
}

#pragma mark - video
- (void)clickedVideoWithId:(int)userId {
    [[ChatLiveManager shareInstance] getVideoChatAutographWithOtherId:userId type:_callType fail:^{
        if ([YLUserDefault userDefault].t_role == 1) {
            [self resumeTimer];
        } else {
            [self setButtonCanClick];
        }
    }];
}

#pragma mark - voice
- (void)callOtherVoiceWithId:(NSInteger)otherId {
    [[VoiceManager shareManager] callOtherWithOtherId:otherId isJiedan:YES chatType:_callType];
    
}

#pragma mark - dealloc
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self stopTimer];
}


@end

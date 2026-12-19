//
//  FaceUnityViewController.m
//  beijing
//
//  Created by 黎 涛 on 2019/7/30.
//  Copyright © 2019 zhou last. All rights reserved.
//

// vc
#import "FaceUnityViewController.h"
// view
#import "FUAPIDemoBar.h"
// other
#import "UIAlertCon+Extension.h"
#import "YLValidExtension.h"
#import "FUUserDefault.h"
// funama 美颜控件
#import "FUManager.h"
#import "FUCamera.h"
#import "FUOpenGLView.h"
#import "FULightingView.h"


@interface FaceUnityViewController ()
<FUAPIDemoBarDelegate,
FUCameraDelegate,
FULightingViewDelegate,
FUMakeUpViewDelegate>
{
    dispatch_semaphore_t signal;
    dispatch_semaphore_t semaphore;
}
@property (strong, nonatomic) FUCamera *mCamera ; //相机
@property (strong, nonatomic) FUAPIDemoBar *demoBar; //下面的工具bar
@property (strong, nonatomic) UILabel *noTrackLabel; //未检测到人脸提示label
@property (strong, nonatomic) FUOpenGLView *renderView; //
@property (strong, nonatomic) FULightingView *lightingView ; //光线控制
@property (strong, nonatomic) UIImageView *adjustImage; //聚焦图片

@property (nonatomic, strong) CIContext      *temporaryContext;
@property (nonatomic, strong) UIImageView *beautiImageView;

@end

@implementation FaceUnityViewController

#pragma mark - vc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.blackColor;
    [SVProgressHUD dismiss];
    
    [self cameraCanUse];
    [self setSubViews];
    [self firstSet]; //初始化设置
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self demoBarSetBeautyDefultParams];
    
    [[FUManager shareManager] loadFilter];
    [self.mCamera startCapture];
    
    /* 轻美妆 */
    [[FUManager shareManager] loadMakeupBundleWithName:@"light_makeup"];
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [self.mCamera resetFocusAndExposureModes];
    [self.mCamera stopCapture];
    
    /* 清一下信息，防止快速切换有人脸信息缓存 */
    [FURenderer onCameraChange];
}

#pragma mark - init set
- (void)firstSet {
    
    //重置曝光值为0
    [self.mCamera setExposureValue:0];
    [self setupLightingValue];
    /* 道具切信号 */
    signal = dispatch_semaphore_create(1);
    /* 后台监听 */
    [self addObserver];
    /* 同步 */
    [[FUManager shareManager] setAsyncTrackFaceEnable:NO];
    /* 最大识别人脸数 */
    [FUManager shareManager].enableMaxFaces = 5;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(touchScreenAction:)];
    [self.renderView addGestureRecognizer:tap];
}

-(void)setupLightingValue{
    //设置默认调节的区间
    self.lightingView.slider.minimumValue = -2;
    self.lightingView.slider.maximumValue = 2;
    self.lightingView.slider.value = 0;
}

- (void)addObserver{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willResignActive) name:UIApplicationWillResignActiveNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didBecomeActive) name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)willResignActive{
    if (self.navigationController.visibleViewController == self) {
        [self.mCamera stopCapture];
        NSLog(@"--------------结束");
        //        self.mCamera = nil;
    }
}

- (void)didBecomeActive{
    if (self.navigationController.visibleViewController == self) {
        [self.mCamera startCapture];
    }
}

- (void)touchScreenAction:(UITapGestureRecognizer *)tap {
    
    if (tap.view == self.renderView) {
        // 聚焦
        if (self.adjustImage.hidden) {
            self.adjustImage.hidden = NO ;
            self.lightingView.hidden = NO ;
        }
        
        CGPoint center = [tap locationInView:self.renderView];
        // 聚焦 + 曝光
        self.mCamera.focusPoint = CGPointMake(center.y/self.view.bounds.size.height, self.mCamera.isFrontCamera ? center.x/self.view.bounds.size.width : 1 - center.x/self.view.bounds.size.width);
        self.mCamera.exposurePoint = CGPointMake(center.y/self.view.bounds.size.height, self.mCamera.isFrontCamera ? center.x/self.view.bounds.size.width : 1 - center.x/self.view.bounds.size.width);
        
        
        // UI
        adjustTime = CFAbsoluteTimeGetCurrent() ;
        self.adjustImage.center = center ;
        self.adjustImage.transform = CGAffineTransformIdentity ;
        [UIView animateWithDuration:0.3 animations:^{
            self.adjustImage.transform = CGAffineTransformMakeScale(0.67, 0.67) ;
        }completion:^(BOOL finished) {
            [self hiddenAdjustViewWithTime:1.0];
        }];
    }
}

static CFAbsoluteTime adjustTime = 0 ;
#pragma mark - FULightingViewDelegate
-(void)lightingViewValueDidChange:(float)value {
    adjustTime = CFAbsoluteTimeGetCurrent() ;
    [self hiddenAdjustViewWithTime:1.3];
    [self.mCamera setExposureValue:value];
}

- (void)hiddenAdjustViewWithTime:(float)time {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(time * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        if (CFAbsoluteTimeGetCurrent() - adjustTime > 1.29) {
            self.adjustImage.hidden = YES ;
            self.lightingView.hidden = YES ;
        }
    });
}

#pragma mark - subViews
- (void)setSubViews {
    
    [self setMainView];
    [self setBeautiBar];
    [self setTopButton];
}

- (void)setMainView {
    _beautiImageView = [[UIImageView alloc] init];
    
    _renderView = [[FUOpenGLView alloc] initWithFrame:self.view.bounds];
    [self.view addSubview:_renderView];
    
    /* 曝光度指示器 */
    _lightingView = [[FULightingView alloc] initWithFrame:CGRectMake(0, 0, 280, 40)];
    _lightingView.center = CGPointMake(self.view.frame.size.width - 20, self.view.frame.size.height / 2 - 60);
    [self.view addSubview:_lightingView];
    _lightingView.delegate = self;
    _lightingView.hidden = YES;
    _lightingView.transform = CGAffineTransformMakeRotation(-M_PI_2);
    
    /* 点击校准知识 */
    _adjustImage = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"camera_校准"]];
    _adjustImage.center = self.view.center;
    _adjustImage.hidden = YES;
    [self.view addSubview:_adjustImage];
    
    /* 未检测到人脸提示 */
    _noTrackLabel = [[UILabel alloc] init];
    _noTrackLabel = [[UILabel alloc] init];
    _noTrackLabel.textColor = [UIColor whiteColor];
    _noTrackLabel.font = [UIFont systemFontOfSize:17];
    _noTrackLabel.textAlignment = NSTextAlignmentCenter;
    _noTrackLabel.text = @"未检测到人脸";
    [self.view addSubview:_noTrackLabel];
    [_noTrackLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
        make.width.mas_equalTo(140);
        make.height.mas_equalTo(22);
    }];
}

- (void)setBeautiBar {
    _demoBar = [[FUAPIDemoBar alloc] init];
    [self demoBarSetBeautyDefultParams];
    [self.view addSubview:_demoBar];
    [_demoBar mas_makeConstraints:^(MASConstraintMaker *make) {
        if (@available(iOS 11.0, *)) {
            make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        } else {
            make.bottom.equalTo(self.view.mas_bottom);
        }
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(231);
    }];
}

- (void)setTopButton {
    UIButton *backBtn = [UIManager initWithButton:CGRectMake(0, SafeAreaTopHeight-64, 88, 88) text:nil font:15.0f textColor:[UIColor clearColor] normalImg:@"PersonCenter_beauty_back" highImg:nil selectedImg:nil];
    [backBtn addTarget:self action:@selector(clickedBackBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    
    UIButton *switchBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-88, SafeAreaTopHeight-64, 88, 88) text:nil font:15.0f textColor:[UIColor clearColor] normalImg:@"PersonCenter_beauty_switch" highImg:nil selectedImg:nil];
    switchBtn.selected = YES;
    [switchBtn addTarget:self action:@selector(clickedSwitchBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:switchBtn];
}

#pragma mark -  FUAPIDemoBarDelegate
/**设置美颜参数*/
- (void)demoBarBeautyParamChanged{
    [self syncBeautyParams];
}

-(void)restDefaultValue:(int)type{
    if (type == 1) {//美肤
        [[FUManager shareManager] setBeautyDefaultParameters:FUBeautyModuleTypeSkin];
    }
    
    if (type == 2) {
        [[FUManager shareManager] setBeautyDefaultParameters:FUBeautyModuleTypeShape];
    }
    
    [self demoBarSetBeautyDefultParams];
}

- (void)syncBeautyParams{
    [FUManager shareManager].skinDetectEnable = _demoBar.skinDetect;
    [FUManager shareManager].blurShape = _demoBar.heavyBlur;
    [FUManager shareManager].blurLevel = _demoBar.blurLevel ;
    [FUManager shareManager].whiteLevel = _demoBar.colorLevel;
    [FUManager shareManager].redLevel = _demoBar.redLevel;
    [FUManager shareManager].eyelightingLevel = _demoBar.eyeBrightLevel;
    [FUManager shareManager].beautyToothLevel = _demoBar.toothWhitenLevel;
    //    [FUManager shareManager].faceShape = _demoBar.faceShape;
    [FUManager shareManager].vLevel = _demoBar.vLevel;
    [FUManager shareManager].eggLevel = _demoBar.eggLevel;
    [FUManager shareManager].narrowLevel = _demoBar.narrowLevel;
    [FUManager shareManager].smallLevel = _demoBar.smallLevel;
    [FUManager shareManager].enlargingLevel = _demoBar.enlargingLevel;
    [FUManager shareManager].thinningLevel = _demoBar.thinningLevel;
    //    [FUManager shareManager].enlargingLevel_new = _demoBar.enlargingLevel_new;
    //    [FUManager shareManager].thinningLevel_new = _demoBar.thinningLevel_new;
    [FUManager shareManager].jewLevel = _demoBar.chinLevel;
    [FUManager shareManager].foreheadLevel = _demoBar.foreheadLevel;
    [FUManager shareManager].noseLevel = _demoBar.noseLevel;
    [FUManager shareManager].mouthLevel = _demoBar.mouthLevel;
    
    /* 暂时解决展示表中，没有显示滤镜，引起bug */
    if (![[FUManager shareManager].beautyFiltersDataSource containsObject:_demoBar.selectedFilter]) {
        [FUUserDefault saveFUManager];
        return;
    }
    [FUManager shareManager].selectedFilter = _demoBar.selectedFilter ;
    [FUManager shareManager].selectedFilterLevel = _demoBar.selectedFilterLevel;
    
    [FUUserDefault saveFUManager];
}

-(void)demoBarShouldShowMessage:(NSString *)message {
    [SVProgressHUD showInfoWithStatus:message];
}

-(void)demoBarDidShowTopView:(BOOL)shown {
    
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.demoBar hiddeTopView];
}

#pragma mark - func
- (void)cameraCanUse {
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
}

- (void)clickedBackBtn {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)clickedSwitchBtn:(UIButton *)sender {
    sender.selected = !sender.selected;
    sender.userInteractionEnabled = NO ;
    dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, 1 * NSEC_PER_SEC);
    dispatch_after(delayTime, dispatch_get_main_queue(), ^(void){
        sender.userInteractionEnabled = YES ;
    });
    
    [self.mCamera changeCameraInputDeviceisFront:sender.selected];
    
    /**切换摄像头要调用此函数*/
    [[FUManager shareManager] onCameraChange];
}

#pragma mark - 初始化bar的值
- (void)demoBarSetBeautyDefultParams {
    _demoBar.delegate = nil ;
    _demoBar.skinDetect = [FUManager shareManager].skinDetectEnable;
    _demoBar.heavyBlur = [FUManager shareManager].blurShape ;
    _demoBar.blurLevel = [FUManager shareManager].blurLevel ;
    _demoBar.colorLevel = [FUManager shareManager].whiteLevel ;
    _demoBar.redLevel = [FUManager shareManager].redLevel;
    _demoBar.eyeBrightLevel = [FUManager shareManager].eyelightingLevel ;
    _demoBar.toothWhitenLevel = [FUManager shareManager].beautyToothLevel ;
    
    _demoBar.vLevel =  [FUManager shareManager].vLevel;
    _demoBar.eggLevel = [FUManager shareManager].eggLevel;
    _demoBar.narrowLevel = [FUManager shareManager].narrowLevel;
    _demoBar.smallLevel = [FUManager shareManager].smallLevel;
    //    _demoBar.faceShape = [FUManager shareManager].faceShape ;
    _demoBar.enlargingLevel = [FUManager shareManager].enlargingLevel ;
    _demoBar.thinningLevel = [FUManager shareManager].thinningLevel ;
    //    _demoBar.enlargingLevel_new = [FUManager shareManager].enlargingLevel_new ;
    //    _demoBar.thinningLevel_new = [FUManager shareManager].thinningLevel_new ;
    _demoBar.chinLevel = [FUManager shareManager].jewLevel ;
    _demoBar.foreheadLevel = [FUManager shareManager].foreheadLevel ;
    _demoBar.noseLevel = [FUManager shareManager].noseLevel ;
    _demoBar.mouthLevel = [FUManager shareManager].mouthLevel ;
    
    _demoBar.filtersDataSource = [FUManager shareManager].filtersDataSource ;
    _demoBar.beautyFiltersDataSource = [FUManager shareManager].beautyFiltersDataSource ;
    _demoBar.filtersCHName = [FUManager shareManager].filtersCHName ;
    _demoBar.selectedFilter = [FUManager shareManager].selectedFilter ;
    _demoBar.selectedFilterLevel = [FUManager shareManager].selectedFilterLevel;
    _demoBar.delegate = self;
    _demoBar.demoBar.makeupView.delegate = self;
    _demoBar.demoBar.selMakeupIndex = _demoBar.demoBar.makeupView.supIndex;
}

#pragma mark - FUCameraDelegate
-(void)didOutputVideoSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    
    CVPixelBufferRef pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) ;
    [[FUManager shareManager] renderItemsToPixelBuffer:pixelBuffer];
    [self.renderView displayPixelBuffer:pixelBuffer];
    dispatch_async(dispatch_get_main_queue(), ^{
        /**判断是否检测到人脸*/
        self.noTrackLabel.hidden = [[FUManager shareManager] isTracking];
    }) ;
    
    [self transBufferToImage:pixelBuffer];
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
        self.beautiImageView.image = image;
    });
}

#pragma mark -  FUMakeUpViewDelegate
-(void)makeupViewDidSelectedNamaStr:(NSString *)namaStr valueArr:(NSArray *)valueArr{
    [[FUManager shareManager] setMakeupItemStr:namaStr valueArr:valueArr];
}

-(void)makeupViewDidSelectedNamaStr:(NSString *)namaStr imageName:(NSString *)imageName{
    [[FUManager shareManager] setMakeupItemParamImage:[UIImage imageNamed:imageName]  param:namaStr];
}

-(void)makeupViewDidChangeValue:(float)value namaValueStr:(NSString *)namaStr{
    
    [[FUManager shareManager] setMakeupItemIntensity:value param:namaStr];
}

-(void)makeupFilter:(NSString *)filterStr value:(float)filterValue{
    if(!filterStr || [filterStr isEqualToString:@""]){
        return;
    }
    self.demoBar.selectedFilter = filterStr;
    self.demoBar.selectedFilterLevel = filterValue;
    [FUManager shareManager].selectedFilter = filterStr ;
    [FUManager shareManager].selectedFilterLevel = filterValue;
    [FUUserDefault saveFUManager];
}

-(NSArray *)jsonToLipRgbaArrayResName:(NSString *)resName{
    NSString *path=[[NSBundle mainBundle] pathForResource:resName ofType:@"json"];
    NSData *data=[[NSData alloc] initWithContentsOfFile:path];
    //解析成字典
    NSDictionary *dic=[NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
    NSArray *rgba = [dic objectForKey:@"rgba"];
    
    if (rgba.count != 4) {
        NSLog(@"颜色json不合法");
    }
    return rgba;
}

#pragma mark - lazy Loading
-(FUCamera *)mCamera {
    if (!_mCamera) {
        _mCamera = [[FUCamera alloc] init];
        _mCamera.delegate = self ;
    }
    return _mCamera ;
}

- (CIContext *)temporaryContext {
    if (!_temporaryContext) {
        _temporaryContext = [CIContext contextWithOptions:nil];
    }
    return _temporaryContext;
}

#pragma mark - dealloc
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


@end

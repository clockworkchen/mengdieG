//
//  NewPersonViewController.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/19.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewPersonViewController.h"
#import "NewPersonHeadView.h"
#import "UIButton+LXMImagePosition.h"
#import "personalCenterHandle.h"
#import "MeDynamicViewController.h"
#import "VIPRechargeViewController.h"
#import "YLSettingController.h"
#import "YLPushManager.h"
#import "YLRechargeVipController.h"
#import "YLNWithDrawController.h"
#import "YLNAccountBalanceController.h"
#import "MessageSettingViewController.h"
#import "DynamicSettingViewController.h"
#import "YLApplyUnionController.h"
#import "YLUnionController.h"
#import "DPScrollNumberLabel.h"
#import "YLNCertifyController.h"
#import "YLEditPersonalController.h"
#import "YLSetupChargingItemsController.h"
#import "YLCertifyNowController.h"
#import "HelpCenterViewController.h"
#import "IndentiViewController.h"
#import "FaceUnityViewController.h"
#import "MyInvitedViewController.h"

@interface NewPersonViewController ()
{
    UIScrollView *scrollView;
    NewPersonHeadView *headView;
    UIImageView *balanceBG;
    
    int balanceNum;
    int withdrawNum;
    BOOL isFirst;
    
    UIView *vipBGView;
}
//个人数据
@property (nonatomic, strong) personalCenterHandle      *personHandle;
@property (nonatomic, strong) UIView *balanceBGView;
@property (nonatomic, strong) DPScrollNumberLabel *balanceLabel;
@property (nonatomic, strong) UIView *withdrawBGView;
@property (nonatomic, strong) DPScrollNumberLabel *withdrawLabel;
@property (nonatomic, assign) int authenticationStatus;
@property (nonatomic, strong) UIButton *anchorBtn;
@property (nonatomic, strong) UIImageView   *getVipImageV;
@property (nonatomic, strong) UILabel       *vipTimeLabel;

@property (nonatomic, assign) BOOL videoSwitch;//视频开关
@property (nonatomic, assign) BOOL voiceSwitch;//语音开关
@property (nonatomic, assign) BOOL chatSwitch;//私信开关

@end

@implementation NewPersonViewController

#pragma mark - vc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    isFirst = YES;
    [self setSubViews];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
    
    [self getDataWithPerson];
    
    [self getDataWithAuthentication];
    
    //防止接口限制
    [self performSelector:@selector(getDataWithRedPackage) withObject:nil afterDelay:1.0];
    [self getDataWithAnchorAddGuild];
    
}

#pragma mark - net
- (void)getDataWithPerson {
    [YLNetworkInterface index:[YLUserDefault userDefault].t_id block:^(personalCenterHandle *handle) {
        [YLUserDefault saveRole:handle.t_role];
        [YLUserDefault saveVip:handle.t_is_vip];
        [YLUserDefault saveSvip:handle.t_is_svip];
        [YLUserDefault saveCity:handle.t_city];
        self.personHandle = handle;
       
        [SLDefaultsHelper saveSLDefaults:handle.nickName key:@"user_nick_name"];
        [SLDefaultsHelper saveSLDefaults:handle.handImg key:@"user_head_image"];

        
        [self->headView setHeaderData:handle];
        
//        if (handle.t_is_vip == 0 || handle.t_is_svip == 0) {
//            self.getVipImageV.hidden = YES;
//            self.vipTimeLabel.hidden = NO;
//            if (handle.t_is_svip == 0) {
//                self.vipTimeLabel.text = [NSString stringWithFormat:@"SVIP将于 %@ 到期",handle.svipEndTime];
//            } else {
//                self.vipTimeLabel.text = [NSString stringWithFormat:@"VIP将于 %@ 到期",handle.endTime];
//            }
//        }
        
        //勿扰
        if (handle.t_is_not_disturb == 1) {
            //关闭
            self.videoSwitch = 1;
        } else {
            //开启
            self.videoSwitch = 0;
        }
        // 语音聊天
        if (handle.t_voice_switch == 1) {
            self.voiceSwitch = 1;
        } else {
            self.voiceSwitch = 0;
        }
        // 私信聊天
        if (handle.t_text_switch == 1) {
            self.chatSwitch = 1;
        } else {
            self.chatSwitch = 0;
        }
        [self resetNotSwitch];
        
        [self setBalanceAnimation];
      
    }];
}
 

    

- (void)getDataWithAuthentication {
    [YLNetworkInterface getUserIsIdentification:[YLUserDefault userDefault].t_id block:^(int certifyType) {
//        [self->headView setAnchorStatus:certifyType];
        self.authenticationStatus = certifyType;
        if (certifyType == 0) {
            [self.anchorBtn setTitle:@"申请审核中" forState:0];
        } else if (certifyType == 1) {
            [self.anchorBtn setTitle:@"收费设置" forState:0];
        } else {
            [self.anchorBtn setTitle:@"申请主播" forState:0];
        }
        [self.anchorBtn setImagePosition:2 spacing:12];
    }];
}

- (void)getDataWithRedPackage {
    [YLNetworkInterface getRedPacketCount:[YLUserDefault userDefault].t_id block:^(int total) {
        if (total > 0) {
            [YLNetworkInterface receiveRedPacket:[YLUserDefault userDefault].t_id block:^(receiveRedPacketHandle *handle) {
                [self getDataWithRedPackage];

                [self getDataWithPerson];
            }];
        }
    }];
}

- (void)setBalanceAnimation {
    int balance = [self.personHandle.amount intValue];
    int withdraw = [self.personHandle.extractGold intValue];
    if (isFirst) {
        _balanceLabel = [[DPScrollNumberLabel alloc] initWithNumber:@(balance) font:[UIFont boldSystemFontOfSize:20] textColor:XZRGB(0x333333)];
        _balanceLabel.frame = CGRectMake((_balanceBGView.width-_balanceLabel.width)/2, (_balanceBGView.height-_balanceLabel.height)/2, _balanceLabel.width, _balanceLabel.height);
        [_balanceBGView addSubview:_balanceLabel];
        
        _withdrawLabel = [[DPScrollNumberLabel alloc] initWithNumber:@(withdraw) font:[UIFont boldSystemFontOfSize:20] textColor:XZRGB(0x222222)];
        _withdrawLabel.frame = CGRectMake((_withdrawBGView.width-_withdrawLabel.width)/2, (_withdrawBGView.height-_withdrawLabel.height)/2, _withdrawLabel.width, _withdrawLabel.height);
        [_withdrawBGView addSubview:_withdrawLabel];
        
        isFirst = NO;
    } else {
        if (balance != balanceNum) {
            [_balanceLabel changeToNumber:@(balance) animated:YES];
            _balanceLabel.frame = CGRectMake((_balanceBGView.width-_balanceLabel.width)/2, (_balanceBGView.height-_balanceLabel.height)/2, _balanceLabel.width, _balanceLabel.height);
        }
        if (withdraw != withdrawNum) {
            [_withdrawLabel changeToNumber:@(withdraw) animated:YES];
            _withdrawLabel.frame = CGRectMake((_withdrawBGView.width-_withdrawLabel.width)/2, (_withdrawBGView.height-_withdrawLabel.height)/2, _withdrawLabel.width, _withdrawLabel.height);
        }
    }
    balanceNum = balance;
    withdrawNum = withdraw;
}

#pragma mark - subViews
- (void)setSubViews {
    scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height-SafeAreaBottomHeight)];
    scrollView.backgroundColor = UIColor.whiteColor;
    scrollView.showsVerticalScrollIndicator = NO;
    scrollView.bounces = NO;
    [self.view addSubview:scrollView];
    
    headView = [[NewPersonHeadView alloc] init];
    [scrollView addSubview:headView];
    
    [self balanceView];
//    [self messageNotificationView];
    
//    UIImageView *bannerImageView = [[UIImageView alloc] initWithFrame:CGRectMake(6, CGRectGetMaxY(balanceBG.frame)+5+5, App_Frame_Width-12, 120)];
//    bannerImageView.image = [UIImage imageNamed:@"newuser_banner"];
//    [scrollView addSubview:bannerImageView];
//    bannerImageView.userInteractionEnabled = YES;
//    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(inviteBannerClick)];
//    [bannerImageView addGestureRecognizer:tap];
    [self vipView];
    
    NSArray *imgArr = @[@"newuser_btn_vip", @"newuser_btn_anchor",@"newuser_btn_identi", @"newuser_btn_cover",@"newuser_btn_gonghui",@"newuser_btn_invite", @"newuser_btn_dynamic",@"newuser_btn_message", @"newuser_btn_help", @"newuser_btn_bueaty", @"newuser_btn_set"];
    NSArray *titleArr = @[@"会员商城", @"申请主播",@"认证管理", @"编辑资料", @"我的公会", @"邀请赚钱",@"发布动态", @"勿扰模式",@"常见问题", @"美颜设置", @"系统设置"];
    CGFloat width = App_Frame_Width/4;
    for (int i = 0; i < imgArr.count; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake((i%4)*width, CGRectGetMaxY(vipBGView.frame)+15+(i/4)*80, width, 100) text:titleArr[i] font:15 textColor:XZRGB(0x868686) normalImg:imgArr[i] highImg:nil selectedImg:nil];
        btn.tag = 1234+i;
        [btn setImagePosition:2 spacing:12];
        [btn addTarget:self action:@selector(buttonClick:) forControlEvents:UIControlEventTouchUpInside];
        [scrollView addSubview:btn];
        if (i == 1) {
            self.anchorBtn = btn;
        }
    }
    
    scrollView.contentSize = CGSizeMake(App_Frame_Width, CGRectGetMaxY(vipBGView.frame)+330);
    
}

- (void)vipView {
    vipBGView = [[UIView alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(balanceBG.frame)+15, App_Frame_Width, App_Frame_Width*74/231)];
    vipBGView.layer.masksToBounds = YES;
    [scrollView addSubview:vipBGView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(VIPButtonClick)];
    [vipBGView addGestureRecognizer:tap];
    
    _getVipImageV = [[UIImageView alloc] initWithFrame:vipBGView.bounds];
    _getVipImageV.image = [UIImage imageNamed:@"newcenter_text_invite"];
    _getVipImageV.contentMode = UIViewContentModeScaleAspectFill;
    [vipBGView addSubview:_getVipImageV];
    
    _vipTimeLabel = [UIManager initWithLabel:CGRectMake(60, 10, vipBGView.width-120, 40) text:@"VIP将于 2020.10.23 到期" font:15 textColor:UIColor.whiteColor];
    _vipTimeLabel.font = [UIFont boldSystemFontOfSize:15];
    _vipTimeLabel.hidden = YES;
    [vipBGView addSubview:_vipTimeLabel];
    
    UIImageView *vipLogo = [[UIImageView alloc] initWithFrame:CGRectMake(vipBGView.width-50, 10, 40, 40)];
   // vipLogo.image = [UIImage imageNamed:@"newcenter_btn_vip"];
    [vipBGView addSubview:vipLogo];
}

- (void)balanceView {
    balanceBG = [[UIImageView alloc] initWithFrame:CGRectMake(7, CGRectGetMaxY(headView.frame), App_Frame_Width-14, 101)];
    balanceBG.image = [UIImage imageNamed:@"newcenter_bg_balance"];
    [scrollView addSubview:balanceBG];
    balanceBG.userInteractionEnabled = YES;
    
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(balanceBG.width/2, (balanceBG.height-60)/2, 1, 60)];
    line.backgroundColor = XZRGB(0xebebeb);
    [balanceBG addSubview:line];
    
    UIButton *rechargeBtn = [UIManager initWithButton:CGRectMake((balanceBG.width/2-60)/2-10, balanceBG.height-42, 60, 26) text:@"充值" font:15 textColor:UIColor.whiteColor normalImg:nil highImg:nil selectedImg:nil];
    rechargeBtn.backgroundColor = XZRGB(0x02cfd1);
    rechargeBtn.layer.masksToBounds = YES;
    rechargeBtn.layer.cornerRadius = 13;
    [rechargeBtn addTarget:self action:@selector(rechargeButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [balanceBG addSubview:rechargeBtn];
    
    UIButton *withdrawBtn = [UIManager initWithButton:CGRectMake((balanceBG.width/2-60)/2+balanceBG.width/2-10, balanceBG.height-42, 60, 26) text:@"提现" font:15 textColor:UIColor.whiteColor normalImg:nil highImg:nil selectedImg:nil];//0xae4ffd
    withdrawBtn.backgroundColor = XZRGB(0xf3bd03);
    withdrawBtn.layer.masksToBounds = YES;
    withdrawBtn.layer.cornerRadius = 13;
    [withdrawBtn addTarget:self action:@selector(withdrawButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [balanceBG addSubview:withdrawBtn];
    
    UILabel *yeLabel = [UIManager initWithLabel:CGRectMake(0, 25, 50, 20) text:@"余额:" font:13 textColor:XZRGB(0x868686)];
    yeLabel.textAlignment = NSTextAlignmentRight;
    [balanceBG addSubview:yeLabel];
    
    _balanceBGView = [[UIView alloc] initWithFrame:CGRectMake(55, 15, balanceBG.width/2-80, 40)];
    [balanceBG addSubview:_balanceBGView];
    UITapGestureRecognizer *balanceTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(balanceLabelClick)];
    [_balanceBGView addGestureRecognizer:balanceTap];
    
    UILabel *syLabel = [UIManager initWithLabel:CGRectMake(balanceBG.width/2, 25, 50, 20) text:@"收益:" font:13 textColor:XZRGB(0x868686)];
    syLabel.textAlignment = NSTextAlignmentRight;
    [balanceBG addSubview:syLabel];
    
    
    UIImageView *yeJT = [[UIImageView alloc] initWithFrame:CGRectMake(balanceBG.width/2-20, 29, 12, 12)];
    yeJT.image = [UIImage imageNamed:@"newcenter_img_jt"];
    [balanceBG addSubview:yeJT];
    _withdrawBGView = [[UIView alloc] initWithFrame:CGRectMake(55+balanceBG.width/2, 15, balanceBG.width/2-80, 40)];
    [balanceBG addSubview:_withdrawBGView];
    UITapGestureRecognizer *syTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(syTap)];
    [_withdrawBGView addGestureRecognizer:syTap];
    
    UIImageView *syJT = [[UIImageView alloc] initWithFrame:CGRectMake(balanceBG.width-30, 29, 12, 12)];
    syJT.image = [UIImage imageNamed:@"newcenter_img_jt"];
    [balanceBG addSubview:syJT];
}

//- (void)messageNotificationView {
//    UIView *notView = [[UIView alloc] initWithFrame:CGRectMake(0, CGRectGetMaxY(balanceBG.frame)+5, App_Frame_Width, 150)];
//    notView.backgroundColor = UIColor.whiteColor;
//    [scrollView addSubview:notView];
//    NSArray *titleArr = @[@"视频聊天", @"语音聊天", @"私信聊天"];
//    for (int i = 0; i < titleArr.count; i ++) {
//        UILabel *titleL = [UIManager initWithLabel:CGRectMake(15, 50*i, 120, 50) text:titleArr[i] font:16 textColor:XZRGB(0x333333)];
//        titleL.textAlignment = NSTextAlignmentLeft;
//        [notView addSubview:titleL];
//
//        UISwitch *openSwitch = [[UISwitch alloc] initWithFrame:CGRectMake(App_Frame_Width - 70, 10+50*i, 60, 30)];
//        openSwitch.onTintColor = XZRGB(0x0bceb0);
//        openSwitch.tag = 555+i;
//        [notView addSubview:openSwitch];
//        if (i == 0) {
//            [openSwitch setOn:self.videoSwitch];
//            [openSwitch addTarget:self action:@selector(videoSwitchClick:) forControlEvents:UIControlEventValueChanged];
//        } else if (i == 1) {
//            [openSwitch setOn:self.voiceSwitch];
//            [openSwitch addTarget:self action:@selector(voiceSwitchClick:) forControlEvents:UIControlEventValueChanged];
//        } else if (i == 2) {
//            [openSwitch setOn:self.chatSwitch];
//            [openSwitch addTarget:self action:@selector(messageSwitchClick:) forControlEvents:UIControlEventValueChanged];
//        }
//
//        if (i != 0) {
//            UIView *line = [[UIView alloc] initWithFrame:CGRectMake(15, 50*i, App_Frame_Width-15, 1)];
//            line.backgroundColor = XZRGB(0xebebeb);
//            [notView addSubview:line];
//        }
//    }
//}

- (void)syTap {
    MyInvitedViewController *myInvite = [[MyInvitedViewController alloc] init];
    [self.navigationController pushViewController:myInvite animated:YES];
}

- (void)resetNotSwitch {
    for (int i = 0; i < 3; i ++) {
        UISwitch *openSwitch = [scrollView viewWithTag:555+i];
        if (i == 0) {
            [openSwitch setOn:self.videoSwitch];
        } else if (i == 1) {
            [openSwitch setOn:self.voiceSwitch];
        } else if (i == 2) {
            [openSwitch setOn:self.chatSwitch];
        }
    }
}

#pragma mark - func
- (void)videoSwitchClick:(UISwitch *)openSwitch {
    [self clickedSwitchBtn:openSwitch index:11111];
}

- (void)voiceSwitchClick:(UISwitch *)openSwitch {
    [self clickedSwitchBtn:openSwitch index:22222];
}

- (void)messageSwitchClick:(UISwitch *)openSwitch {
    [self clickedSwitchBtn:openSwitch index:33333];
}

- (void)clickedSwitchBtn:(UISwitch *)sender index:(NSInteger)index {
    int isOn = sender.isOn;
    int type = 1;
    NSString *tip = @"";
    if (index == 11111) {
        type = 1;
        tip = @"关闭视频聊天后,您将收不到视频邀请";
    } else if (index == 22222) {
        type = 2;
        tip = @"关闭语音聊天后,您将收不到语音邀请";
    } else if (index == 33333) {
        type = 3;
        tip = @"关闭私信聊天后,您将收不到私聊消息";
    }
    [self switchButtonClick:isOn tip:tip type:type];
}

- (void)switchButtonClick:(int)isOn tip:(NSString *)tip type:(int)type{
    [SVProgressHUD show];
    [YLNetworkInterface setUpChatSwitchType:type switchType:isOn block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD dismiss];
            if (isOn == NO) {
                [SVProgressHUD showInfoWithStatus:tip];
            } else {
                [SVProgressHUD showSuccessWithStatus:@"设置成功"];
            }
            if (type == 1) {
                self.videoSwitch = isOn;
            } else if (type == 2) {
                self.voiceSwitch = isOn;
            } else if (type == 3) {
                self.chatSwitch = isOn;
            }
        }
    }];
}

#pragma mark - func
- (void)balanceLabelClick {
    YLNAccountBalanceController *accountBalanceVC = [YLNAccountBalanceController new];
    accountBalanceVC.title = @"账号余额";
    [self.navigationController pushViewController:accountBalanceVC animated:YES];
}

- (void)rechargeButtonClick {
    YLRechargeVipController *rechargeVipVC = [YLRechargeVipController new];
    [self.navigationController pushViewController:rechargeVipVC animated:YES];
}

- (void)withdrawButtonClick {
    if (_personHandle.idcardIdentity != 1) {
        [SVProgressHUD showInfoWithStatus:@"身份认证通过的用户可使用提现功能"];
        return;
    }
    YLNWithDrawController *withdrawVC = [YLNWithDrawController new];
    withdrawVC.title  = @"提现";
    withdrawVC.balance= [NSString stringWithFormat:@"%@",_personHandle.extractGold];
    [self.navigationController pushViewController:withdrawVC animated:YES];
}



- (void)applyForAnchorButtonClick {
    if (_authenticationStatus == 2) {
        //未认证跳到认证界面
        if (_personHandle.t_sex == 1) {
            [SVProgressHUD showInfoWithStatus:@"暂未开通男主播功能！"];
        }else{
            YLNCertifyController *applyCertificationVC = [YLNCertifyController new];
            applyCertificationVC.title = @"申请认证";
            [self.navigationController pushViewController:applyCertificationVC animated:YES];
        }
    } else if (_authenticationStatus == 1) {
        //认证过后设置收费情况
        YLSetupChargingItemsController *setchargeVC = [YLSetupChargingItemsController new];
        setchargeVC.title = @"收费设置";
        [self.navigationController pushViewController:setchargeVC animated:YES];
    } else {
        YLCertifyNowController *CertifyNowVC = [YLCertifyNowController new];
        CertifyNowVC.title = @"主播资料审核中";
        [self.navigationController pushViewController:CertifyNowVC animated:YES];
    }
}

- (void)VIPButtonClick {
    // 邀请有奖
    [YLPushManager pushInvite];
}

- (void)buttonClick:(UIButton *)sender {
    NSInteger index = sender.tag-1234;
    if (index == 0) {
        // 邀请有奖
        
        // 会员商城
        VIPRechargeViewController *vipVC = [[VIPRechargeViewController alloc] init];
        vipVC.vipEndTime = _personHandle.endTime;
        vipVC.svipEndTime = _personHandle.svipEndTime;
        [self.navigationController pushViewController:vipVC animated:YES];
    } else if (index == 1) {
        // 申请主播
        [self applyForAnchorButtonClick];
        
    }else if (index == 2){
        IndentiViewController *tableVC = [[IndentiViewController alloc] init];
        [self.navigationController pushViewController:tableVC animated:YES];
    }else if (index == 3){
        // 编辑资料
        YLEditPersonalController *editPersonalInfoVC = [YLEditPersonalController new];
        editPersonalInfoVC.title = @"编辑资料";
        [self.navigationController pushViewController:editPersonalInfoVC animated:YES];
   
        
    } else if (index == 4) {
        //公会
        if (_personHandle.isGuild == 0) {
            //未申请
            [self showUnionAlertView];
        }else if (_personHandle.isGuild == 1){
            //审核中
            [SVProgressHUD showInfoWithStatus:@"您的公会正在审核中"];
        }else if (_personHandle.isGuild == 2){
            //已通过审核
            YLUnionController *unionVC = [YLUnionController new];
            [self.navigationController pushViewController:unionVC animated:YES];
        }else{
            //下架
            [SVProgressHUD showInfoWithStatus:@"您的公会已下架,请联系客服!"];
        }
    } else if (index == 5)
    {
        // 邀请管理
        [YLPushManager pushInvite];
        
    }else if (index == 6)
    {
        // 发布动态
        DynamicSettingViewController *setVC = [[DynamicSettingViewController alloc] init];
        [self.navigationController pushViewController:setVC animated:YES];
        
    } else if (index == 7) {
        //消息
        MessageSettingViewController *setVC = [[MessageSettingViewController alloc] init];
        [self.navigationController pushViewController:setVC animated:YES];

    } else if (index == 8) {
        //帮助
        HelpCenterViewController *vc = [[HelpCenterViewController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
    } else if (index == 9) {
        [SVProgressHUD showWithStatus:@"努力加载中..."];
        FaceUnityViewController *faceUnityVC = [[FaceUnityViewController alloc] init];
        faceUnityVC.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:faceUnityVC animated:YES completion:nil];
    } else if (index == 10) {
           //设置
           YLSettingController *settingVC = [YLSettingController new];
           settingVC.title = @"系统设置";
           settingVC.pcHandle = _personHandle;
           [self.navigationController pushViewController:settingVC animated:YES];
    } 
}

- (void)showUnionAlertView {
    [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:@"建议旗下有10名以上主播的家族长（公会）申请，否则可能你的申请无法通过审核。" alertControllerSheetActionTitles:nil alertControllerSureActionTitle:nil alertControllerCancelActionTitle:@"确定" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{

    } alertControllerAlertCancelActionBlock:^{
        YLApplyUnionController *applyUnionVC = [YLApplyUnionController new];
        applyUnionVC.title = @"创建公会";
        [self.navigationController pushViewController:applyUnionVC animated:YES];
    }];
}

- (void)getDataWithAnchorAddGuild {
    WEAKSELF
    [YLNetworkInterface getAnchorAddGuild:[YLUserDefault userDefault].t_id block:^(anchorAddGuildHandle *handle) {
        NSString *somebody = handle.t_admin_name;
        NSString *somePublic = handle.t_guild_name;
        
        if (handle != nil && ![NSString isNullOrEmpty:somebody] && ![NSString isNullOrEmpty:somePublic]) {
            
            [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:[NSString stringWithFormat:@"%@邀请您加入%@公会",somebody,somePublic] alertControllerSheetActionTitles:nil alertControllerSureActionTitle:@"接受" alertControllerCancelActionTitle:@"拒绝" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{
                [weakSelf postDataWithApplyGuild:handle.t_id isApply:1];
            } alertControllerAlertCancelActionBlock:^{
                [weakSelf postDataWithApplyGuild:handle.t_id isApply:0];
            }];
        }
    }];
}

- (void)postDataWithApplyGuild:(int)guildId isApply:(int)isApply {
    [YLNetworkInterface isApplyGuild:[YLUserDefault userDefault].t_id guildId:guildId isApply:isApply block:^(BOOL isSuccess) {
    }];
}


@end

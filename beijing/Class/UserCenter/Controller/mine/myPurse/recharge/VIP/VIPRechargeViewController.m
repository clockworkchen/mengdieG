//
//  VIPRechargeViewController.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "VIPRechargeViewController.h"
#import "VIPSVIPView.h"
#import "VipRechargeTypeAlertView.h"
#import "WebPayViewController.h"
#import "WXApiManager.h"
#import <WXApi.h>
#import <TencentOpenAPI/TencentOAuth.h>
#import "apliManager.h"

typedef enum
{
    YLNewPayMethodAply= -1,//支付宝
    YLNewPayMethodWechat = -2,//微信
    YLNewPayMethodAply1 = -3,//第四方支付
    YLNewPayMethodWeb = -4,
    YLNewPayMethodWeMiniP = -5, //微信小程序
    YLNewPayMethodAlipayMIniP = -6, //支付派支付宝
}YLNewPayMethod;

@interface VIPRechargeViewController ()<UIScrollViewDelegate>
{
    UIButton *vipBtn;
    UIButton *svipBtn;
    UIButton *selectedBtn;
    UIView *btnLine;
    UIScrollView *mainScr;
    
    VIPSVIPView *vipView;
    VIPSVIPView *svipView;
    
    int rechargeID; // 一个月  三个月
    int payDeployId; //支付类型配置编号
    YLNewPayMethod vip_payMethod;//vip充值页面的支付方式；
}

@property (nonatomic, strong) NSArray *typeArray;

@end

@implementation VIPRechargeViewController

#pragma mark - VC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self setSubViews];
    
    [self vipPayList];
    [self loadRechargeTypeListIsFirst:YES];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [YLNetworkInterface index:[YLUserDefault userDefault].t_id block:^(personalCenterHandle *handle) {
        [YLUserDefault saveVip:handle.t_is_vip];
        [YLUserDefault saveSvip:handle.t_is_svip];
    }];
    [SVProgressHUD dismiss];
}

#pragma mark - net
- (void)loadRechargeTypeListIsFirst:(BOOL)isFirst {
    [YLNetworkInterface getPayType:^(NSMutableArray *listArray) {
        if ([listArray count] > 0) {
            self.typeArray = listArray;

            NSDictionary *dic = [listArray firstObject];
            int type   = [dic[@"payType"] intValue];
            self->vip_payMethod = type;
            self->payDeployId = [dic[@"t_id"] intValue];
            if (isFirst == NO) {
                [self showTypeAlert];
            }
        } else {
            [SVProgressHUD showInfoWithStatus:@"获取充值方式列表失败"];
        }
    }];
}

- (void)vipPayList {
    [YLNetworkInterface getVIPSetMealType:0 List:^(NSMutableArray *listArray) {
        [self->vipView setPayListViewData:listArray];
    }];
    [YLNetworkInterface getVIPSetMealType:2 List:^(NSMutableArray *listArray) {
        [self->svipView setPayListViewData:listArray];
    }];
}

#pragma mark - func
- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)topButtonClick:(UIButton *)sender {
    if (sender.tag == 100) {
        selectedBtn = vipBtn;
        [mainScr setContentOffset:CGPointMake(0, 0) animated:YES];
    } else {
        selectedBtn = svipBtn;
        [mainScr setContentOffset:CGPointMake(App_Frame_Width, 0) animated:YES];
    }
//    [self changeSelectedButton];
}

- (void)changeSelectedButton {
    if (selectedBtn == vipBtn) {
        [UIView animateWithDuration:0.4 animations:^{
            self->vipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
            self->svipBtn.titleLabel.font = [UIFont systemFontOfSize:16];
            self->btnLine.x = self->vipBtn.x+67;
        }];
    } else {
        [UIView animateWithDuration:0.4 animations:^{
            self->vipBtn.titleLabel.font = [UIFont systemFontOfSize:16];
            self->svipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
            self->btnLine.x = self->svipBtn.x+67;
        }];
    }
}

#pragma mark - pay
- (void)payWithId:(int)payId issvip:(BOOL)issvip{
    rechargeID = payId;
    if (self.typeArray.count == 0) {
           [self loadRechargeTypeListIsFirst:NO];
       } else {
           [self showTypeAlert];
       }
}

- (void)showTypeAlert {
    VipRechargeTypeAlertView *alertView = [[VipRechargeTypeAlertView alloc] initWithTypeArray:self.typeArray];
    WEAKSELF;
    alertView.didSelectedType = ^(NSInteger typeId, NSInteger type) {
        [weakSelf payWithType:type typeId:typeId];
    };
    [self.view addSubview:alertView];
}

- (void)payWithType:(NSInteger)type typeId:(NSInteger)typeId {
    vip_payMethod = (int)type;
    payDeployId = (int)typeId;
    if (type == YLNewPayMethodAply) {
        //支付宝
        [self apliyPay];
    } else if (type == YLNewPayMethodWechat) {
        //微信
        [self wechatPay];
    } else if (type == -3 || type == -4) {
        //网页
        [self webPay];
    } else if (type == -5) {
        //支付派  微信小程序
        [self weChatMiniProgramPay];
    } else if (type == -6) {
        // 支付派 支付宝
        [self alipayMiniProgramPay];
    } else if (type == -7) {
        [self SDAlipay];
    } else if (type == -8) {
        [self SDWechatPay];
    } else if (type == -9) {
        [self SDUPPay];
    }
}

#pragma mark - 杉德
- (void)SDAlipay {
    [YLNetworkInterface vipStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:payData];
        [dict setValue:@"[{\"sc\":\"wzsc://\",\"s\":\"iOS\",\"id\":\"com.tencent.tmgp.sgame\",\"n\":\"支付宝\"}]" forKey:@"meta_option"];
        
        UIViewController *nowVC = [SLHelper getCurrentVC];
#if TARGET_IPHONE_SIMULATOR
        // DOYAN
#else
        PySdkViewController *paySDK = [[PySdkViewController alloc] init];
        [paySDK alipay:dict];
        [nowVC.navigationController pushViewController:paySDK animated:YES];
        [paySDK.navigationController setNavigationBarHidden:NO];
        [paySDK.navigationItem setTitle:@"支付"];
#endif
    }];
}

- (void)SDWechatPay {
    
}

- (void)SDUPPay {
    [YLNetworkInterface vipStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:payData];
        [dict setValue:@"[{\"sc\":\"testapp://\",\"s\":\"iOS\",\"id\":\"com.pay.paytypetest\",\"n\":\"云闪付\"}]" forKey:@"meta_option"];
#if TARGET_IPHONE_SIMULATOR
        // DOYAN
#else
        PySdkViewController *paySDK = [[PySdkViewController alloc] init];
                       
        UIViewController *nowVC = [SLHelper getCurrentVC];
        paySDK.UPPayPayBlock = ^(NSString * tn){
            [[UPPaymentControl defaultControl] startPay:tn fromScheme:@"UPPayDemo://" mode:@"00" viewController:nowVC];
        };
                
        [paySDK UPPay:dict];
        [nowVC.navigationController pushViewController:paySDK animated:YES];
        [paySDK.navigationController setNavigationBarHidden:NO];
        [paySDK.navigationItem setTitle:@"支付"];
#endif
    }];
    
}

#pragma mark - 支付派 支付宝
- (void)alipayMiniProgramPay {
    [YLNetworkInterface vipStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        NSString *path = payData[@"path"];
       WebPayViewController *vc = [[WebPayViewController alloc] init];
       vc.webUrl = path;
       [self.navigationController pushViewController:vc animated:YES];
    }];
}

- (void)newAlipayMiniProgramPay {
    [YLNetworkInterface vipStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        [self pushToSafariWithDic:payData];
    }];
}

- (void)pushToSafariWithDic:(NSDictionary *)dic {
    NSString *webUrl = [NSString stringWithFormat:@"%@/app/aliH5Pay.html", INTERFACEADDRESS];
    NSString *body = nil;
    for (NSString *key in dic.allKeys) {
        if ([self isEmptyString: body]) {
            body = [NSString stringWithFormat:@"%@=%@",key,dic[key]];
        }else{
            body = [NSString stringWithFormat:@"%@&%@=%@",body,key,dic[key]];
        }
    }
    if (body.length > 0) {
        webUrl = [NSString stringWithFormat:@"%@?%@", webUrl, body];
    }
    
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:webUrl]];
}

- (BOOL)isEmptyString:(NSString *)string
{
    if (string == nil || [string isKindOfClass:[NSNull class]] || [string isEqualToString:@"null"] ||
        [string isEqualToString:@"(null)"] || [string isEqualToString:@""] ||
        [string isEqualToString:@" "]) {
        return YES;
    }
    if ([[string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] length] ==
        0) {
        return YES;
    }
    return NO;
}

#pragma mark - 支付派 微信
- (void)weChatMiniProgramPay {
    [YLNetworkInterface vipStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {

        [self jumpWeChatMiniProgram:payData];
    }];
}

- (void)jumpWeChatMiniProgram:(NSDictionary *)dic {
    WXLaunchMiniProgramReq * req = [WXLaunchMiniProgramReq object];
    req.userName = dic[@"userName"];
    req.path = dic[@"path"];
    req.miniProgramType = 0;
    [WXApi sendReq:req completion:nil];
}

#pragma mark - webPay
- (void)webPay {
    [YLNetworkInterface vipStoreValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId  block:^(weixinPayHandle *payHandle,NSString *apliOrderInfo) {

        WebPayViewController *vc = [[WebPayViewController alloc] init];
        vc.webUrl = apliOrderInfo;
        [self.navigationController pushViewController:vc animated:YES];
    }];
}

#pragma mark ---- 支付宝支付
- (void)apliyPay
{
    [YLNetworkInterface vipStoreValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId  block:^(weixinPayHandle *payHandle,NSString *apliOrderInfo) {
        [[apliManager sharePayManager]handleOrderPayWithParams:apliOrderInfo block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD showInfoWithStatus:@"充值成功"];
            [self.navigationController popToRootViewControllerAnimated:YES];
        }
        }];
    }];
}

#pragma mark ---- 微信支付
- (void)wechatPay {
    [YLNetworkInterface vipStoreValue:[YLUserDefault userDefault].t_id setMealId:rechargeID payType:vip_payMethod payDeployId:payDeployId block:^(weixinPayHandle *payHandle,NSString *apliOrderInfo) {
        PayReq* req             = [[PayReq alloc] init];
        req.partnerId           = payHandle.partnerid;
        req.prepayId            = payHandle.prepayid;
        req.nonceStr            = payHandle.noncestr;
        req.timeStamp           = [payHandle.timestamp intValue];
        req.package             = payHandle.package;
        req.sign                = payHandle.sign;
        [WXApi sendReq:req completion:^(BOOL success) {
            
        }];
    }];
}


- (void)managerDidRecvWechatPayResponse:(PayResp *)response {
    switch (response.errCode) {
        case WXSuccess:
            [SVProgressHUD showInfoWithStatus:@"VIP开通成功"];
            [self.navigationController popViewControllerAnimated:YES];
            break;
        default:
            [SVProgressHUD showInfoWithStatus:@"VIP开通失败"];
            break;
    }
}

#pragma mark - setSubViews
- (void)setSubViews {
    UIImageView *topBG = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 200+(SafeAreaTopHeight-64))];
    topBG.image = [UIImage imageNamed:@"vip_img_topbg"];
    [self.view addSubview:topBG];
    
    UIButton *backBtn = [UIManager initWithButton:CGRectMake(0, SafeAreaTopHeight-44, 44, 44) text:@"" font:1 textColor:nil normalImg:@"AnthorDetail_back_black" highImg:nil selectedImg:nil];
    [backBtn addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backBtn];
    
    UIImageView *headImageView = [[UIImageView alloc] initWithFrame:CGRectMake(App_Frame_Width-50, SafeAreaTopHeight-35-4.5, 35, 35)];
    headImageView.layer.masksToBounds = YES;
    headImageView.layer.cornerRadius = 17.5;
    headImageView.image = [YLUserDefault userDefault].headImage;
    [self.view addSubview:headImageView];
    
    CGFloat gap = (App_Frame_Width-300)/2;
    vipBtn = [UIManager initWithButton:CGRectMake(gap, 70+(SafeAreaTopHeight-64), 150, 40) text:@"普通VIP" font:16 textColor:XZRGB(0x653100) normalImg:nil highImg:nil selectedImg:nil];
    vipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    vipBtn.tag = 100;
    [vipBtn addTarget:self action:@selector(topButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:vipBtn];
    selectedBtn = vipBtn;
    
    svipBtn = [UIManager initWithButton:CGRectMake(gap+150, 70+(SafeAreaTopHeight-64), 150, 40) text:@"超级VIP" font:16 textColor:XZRGB(0x653100) normalImg:nil highImg:nil selectedImg:nil];
    svipBtn.tag = 101;
    [svipBtn addTarget:self action:@selector(topButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:svipBtn];
    
    btnLine = [[UIView alloc] initWithFrame:CGRectMake(vipBtn.x+67, 107+(SafeAreaTopHeight-64), 16, 5)];
    btnLine.backgroundColor = XZRGB(0x653100);
    btnLine.layer.masksToBounds = YES;
    btnLine.layer.cornerRadius = 2.5;
    [self.view addSubview:btnLine];
    
    CGFloat scrTop = topBG.height-73;
    mainScr = [[UIScrollView alloc] initWithFrame:CGRectMake(0, scrTop, App_Frame_Width, APP_Frame_Height-scrTop)];
    mainScr.backgroundColor = UIColor.clearColor;
    mainScr.showsVerticalScrollIndicator = NO;
    mainScr.showsHorizontalScrollIndicator = NO;
    mainScr.pagingEnabled = YES;
    mainScr.bounces = NO;
    mainScr.delegate = self;
    mainScr.contentSize = CGSizeMake(App_Frame_Width*2, mainScr.height);
    [self.view addSubview:mainScr];
    
    vipView = [[VIPSVIPView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, mainScr.height) Type:0];
    vipView.endTime = self.vipEndTime;
    WEAKSELF;
    vipView.payButtonClick = ^(int payHandleId) {
        [weakSelf payWithId:payHandleId issvip:NO];
    };
    [mainScr addSubview:vipView];
    
    svipView = [[VIPSVIPView alloc] initWithFrame:CGRectMake(App_Frame_Width, 0, App_Frame_Width, mainScr.height) Type:1];
    svipView.endTime = self.svipEndTime;
    svipView.payButtonClick = ^(int payHandleId) {
        [weakSelf payWithId:payHandleId issvip:YES];
    };
    [mainScr addSubview:svipView];
    if (self.selectedType == 1) {
        [mainScr setContentOffset:CGPointMake(App_Frame_Width, 0) animated:NO];
        vipBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        svipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
        btnLine.x = self->svipBtn.x+67;
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (scrollView.contentOffset.x > App_Frame_Width/2) {
        selectedBtn = svipBtn;
    } else {
        selectedBtn = vipBtn;
    }
    [self changeSelectedButton];
}

//- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
//    if(decelerate == NO){
//        [self scrollViewDidEndDecelerating:scrollView];
//    }
//}
//
//- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
//    if (scrollView.contentOffset.x == App_Frame_Width) {
//        selectedBtn = svipBtn;
//    } else {
//        selectedBtn = vipBtn;
//    }
//    [self changeSelectedButton];
//}
 

@end

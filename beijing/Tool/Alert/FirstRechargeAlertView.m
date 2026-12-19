//
//  FirstRechargeAlertView.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/20.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "FirstRechargeAlertView.h"
#import "VipRechargeTypeAlertView.h"
#import "YLNetworkInterface.h"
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

@implementation FirstRechargeAlertView
{
    int payId;
    NSArray *typeArray;
    int payDeployId;
    int coin_payMethod;
}

- (instancetype)initWithData:(NSDictionary *)dataDic {
    self = [super init];
    if (self) {
        self.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
        self.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.4];
        payId = 0;
        [self setSubViewsWithData:dataDic];
        [self loadRechargeTypeListIsFirst:YES];
    }
    return self;
}

- (void)loadRechargeTypeListIsFirst:(BOOL)isFirst {
    [YLNetworkInterface getPayType:^(NSMutableArray *listArray) {
        if ([listArray count] > 0) {
            self->typeArray = listArray;

            if (isFirst == NO) {
                [self showTypeAlert];
            }
        } else {
            [SVProgressHUD showInfoWithStatus:@"获取充值方式列表失败"];
        }
    }];
}

- (void)setSubViewsWithData:(NSDictionary *)dataDic {
    payId = [[NSString stringWithFormat:@"%@", dataDic[@"t_id"]] intValue];
    UIImageView *bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake((App_Frame_Width-305)/2, (APP_Frame_Height-365)/2-20, 305, 365)];
    bgImageView.image = [UIImage imageNamed:@"firstRechargebg"];
    bgImageView.userInteractionEnabled = YES;
    [self addSubview:bgImageView];
    
    UILabel *contentLabel = [UIManager initWithLabel:CGRectMake(40, 195, bgImageView.width-80, 90) text:dataDic[@"info"] font:15 textColor:XZRGB(0x333333)];
    contentLabel.numberOfLines = 0;
    contentLabel.textAlignment = NSTextAlignmentLeft;
    [bgImageView addSubview:contentLabel];
    
    UIButton *rechargeBtn = [UIManager initWithButton:CGRectMake((bgImageView.width-120)/2, bgImageView.height-70, 120, 36) text:[NSString stringWithFormat:@"充值%@元", dataDic[@"t_money"]] font:15 textColor:UIColor.whiteColor normalImg:nil highImg:nil selectedImg:nil];
    rechargeBtn.backgroundColor = XZRGB(0x00cd61);
    rechargeBtn.layer.masksToBounds = YES;
    rechargeBtn.layer.cornerRadius = rechargeBtn.height/2;
    [rechargeBtn addTarget:self action:@selector(rechargeButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [bgImageView addSubview:rechargeBtn];
    
    UIButton *closeBtn = [UIManager initWithButton:CGRectMake((App_Frame_Width-40)/2, CGRectGetMaxY(bgImageView.frame)+10, 40, 40) text:@"" font:1 textColor:nil normalImg:@"autoCall_close" highImg:nil selectedImg:nil];
    [closeBtn addTarget:self action:@selector(remove) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:closeBtn];
}

- (void)show {
    UIWindow *window = [[UIApplication sharedApplication] keyWindow];
    [window addSubview:self];
}

- (void)remove {
    [self removeFromSuperview];
}

- (void)rechargeButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    
    if (typeArray.count == 0) {
        [self loadRechargeTypeListIsFirst:NO];
    } else {
        [self showTypeAlert];
    }
}

- (void)showTypeAlert {
    VipRechargeTypeAlertView *alertView = [[VipRechargeTypeAlertView alloc] initWithTypeArray:typeArray];
    WEAKSELF;
    alertView.didSelectedType = ^(NSInteger typeId, NSInteger type) {
        [weakSelf payWithType:type typeId:typeId];
    };
    [self addSubview:alertView];
}

- (void)payWithType:(NSInteger)type typeId:(NSInteger)typeId {
    payDeployId = (int)typeId;
    coin_payMethod = (int)type;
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
    } else if (coin_payMethod == -7) {
        [self SDAlipay];
    } else if (coin_payMethod == -8) {
        [self SDWechatPay];
    } else if (coin_payMethod == -9) {
        [self SDUPPay];
    }
    [self remove];
}

#pragma mark - 杉德
- (void)SDAlipay {
    [YLNetworkInterface goldStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:payData];
        [dict setValue:@"[{\"sc\":\"wzsc://\",\"s\":\"iOS\",\"id\":\"com.tencent.tmgp.sgame\",\"n\":\"支付宝\"}]" forKey:@"meta_option"];
#if TARGET_IPHONE_SIMULATOR
        // DOYAN
#else
        UIViewController *nowVC = [SLHelper getCurrentVC];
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
    [YLNetworkInterface goldStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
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
    UIViewController *nowVC = [SLHelper getCurrentVC];
    [YLNetworkInterface goldStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        NSString *path = payData[@"path"];
        WebPayViewController *vc = [[WebPayViewController alloc] init];
        vc.webUrl = path;
        [nowVC.navigationController pushViewController:vc animated:YES];
    }];
}

#pragma mark - 支付派 微信
- (void)weChatMiniProgramPay {
    [YLNetworkInterface goldStoreWeMiniPPayValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId success:^(NSDictionary *payData) {
        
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
    UIViewController *nowVC = [SLHelper getCurrentVC];
    [YLNetworkInterface goldStoreValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId block:^(weixinPayHandle *hanle, NSString *apliOrderInfo) {
        WebPayViewController *vc = [[WebPayViewController alloc] init];
        vc.webUrl = apliOrderInfo;
        [nowVC.navigationController pushViewController:vc animated:YES];
    }];
}

#pragma mark ---- 支付宝支付
- (void)apliyPay {
    [YLNetworkInterface goldStoreValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId block:^(weixinPayHandle *hanle, NSString *apliOrderInfo) {
        [[apliManager sharePayManager] handleOrderPayWithParams:apliOrderInfo block:^(BOOL isSuccess) {
            if (isSuccess) {
                [SVProgressHUD showInfoWithStatus:@"金币充值成功"];
            }
        }];
    }];
}

#pragma mark ---- 微信支付
- (void)wechatPay {
    [YLNetworkInterface goldStoreValue:[YLUserDefault userDefault].t_id setMealId:payId payType:coin_payMethod payDeployId:payDeployId block:^(weixinPayHandle *hanle, NSString *apliOrderInfo) {
        PayReq* req             = [[PayReq alloc] init];
        req.partnerId           = hanle.partnerid;
        req.prepayId            = hanle.prepayid;
        req.nonceStr            = hanle.noncestr;
        req.timeStamp           = [hanle.timestamp intValue];
        req.package             = hanle.package;
        req.sign                = hanle.sign;
        [WXApi sendReq:req completion:nil];
    }];
}

- (void)managerDidRecvWechatPayResponse:(PayResp *)response {
    switch (response.errCode) {
        case WXSuccess:
            [SVProgressHUD showInfoWithStatus:@"充值成功"];
            break;
        default:
            [SVProgressHUD showInfoWithStatus:@"充值失败"];
            break;
    }
}

@end

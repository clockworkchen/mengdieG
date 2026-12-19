//
//  CallAnchorGoldAlertView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/16.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "CallAnchorGoldAlertView.h"
#import "ToolManager.h"

@implementation CallAnchorGoldAlertView

- (instancetype)initWithType:(int)type price:(NSString *)price {
    self = [super init];
    if (self) {
        self.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.4];
        self.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
        [self setSubViewsWithType:type price:price];
        UIWindow *window = [[UIApplication sharedApplication] keyWindow];
        [window addSubview:self];
    }
    return self;
}

- (void)setSubViewsWithType:(int)type price:(NSString *)price {
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(45, (APP_Frame_Height-180)/2, App_Frame_Width-90, 180)];
    bgView.backgroundColor = UIColor.whiteColor;
    bgView.layer.masksToBounds = YES;
    bgView.layer.cornerRadius = 10;
    [self addSubview:bgView];
    
    NSString *titleStr;
//    NSString *titleLogo;
    NSString *buttonLogo;
    if (type == 0) {
        titleStr = @"语音";
//        titleLogo = @"newdetail_alert_voicelogo";
        buttonLogo = @"message_voice_white";
    } else {
        titleStr = @"视频";
//        titleLogo = @"newdetail_alert_videologo";
        buttonLogo = @"message_video_white";
    }
    
//    UIImageView *titleLogoImg = [[UIImageView alloc] initWithFrame:CGRectMake(23, 30, 25, 25)];
//    titleLogoImg.image = [UIImage imageNamed:titleLogo];
//    [bgView addSubview:titleLogoImg];
    
    UILabel *titleLabel = [UIManager initWithLabel:CGRectMake(25, 15, bgView.width-50, 70) text:[NSString stringWithFormat:@"将向对方发起%@通话\n%@金币/分钟", titleStr, price] font:18 textColor:XZRGB(0x333333)];
    titleLabel.numberOfLines = 2;
    [bgView addSubview:titleLabel];
    
    //渐变从左到右 fb893c  fa0124
    UIView *btnView = [[UIView alloc] initWithFrame:CGRectMake((bgView.width-140)/2, bgView.height-80, 140, 36)];
    [ToolManager mutableColor:XZRGB(0x23a9fe) end:XZRGB(0xe84cde) isH:YES view:btnView];
    btnView.layer.masksToBounds = YES;
    btnView.layer.cornerRadius = 18;
    [bgView addSubview:btnView];
    
    UIButton *sureBtn = [UIManager initWithButton:CGRectMake(0, 0, 140, 36) text:[NSString stringWithFormat:@"与Ta%@", titleStr] font:15 textColor:UIColor.whiteColor normalImg:buttonLogo highImg:nil selectedImg:nil];
    [sureBtn setImagePosition:0 spacing:10];
    [sureBtn addTarget:self action:@selector(sure) forControlEvents:UIControlEventTouchUpInside];
    [btnView addSubview:sureBtn];
    
    UIButton *cancleBtn = [UIManager initWithButton:CGRectMake((bgView.width-140)/2, bgView.height-38, 140, 30) text:@"取消" font:15 textColor:XZRGB(0x868686) normalImg:nil highImg:nil selectedImg:nil];
    [cancleBtn addTarget:self action:@selector(remove) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:cancleBtn];
}

- (void)sure {
    [self removeFromSuperview];
    if (self.sureButtonClick) {
        self.sureButtonClick();
    }
}

- (void)remove {
    [self removeFromSuperview];
}

@end

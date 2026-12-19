//
//  GuardAlertView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/15.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "GuardAlertView.h"

@implementation GuardAlertView
{
    UILabel *contentLabel;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
        self.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.4];
        [self setSubViews];
    }
    return self;
}

- (void)setSubViews {
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(40, (APP_Frame_Height-180)/2, App_Frame_Width-80, 180)];
    bgView.backgroundColor = UIColor.whiteColor;
    bgView.layer.masksToBounds = YES;
    bgView.layer.cornerRadius = 12;
    [self addSubview:bgView];
    
    contentLabel = [UIManager initWithLabel:CGRectMake(40, 55, bgView.width-80, 65) text:@"是否愿意消费1314金币，购买1个守护符守护她" font:15 textColor:XZRGB(0x999999)];
    contentLabel.numberOfLines = 2;
    [bgView addSubview:contentLabel];
    
    CGFloat width = (bgView.width-140)/2;
    UIButton *cancleBtn = [UIManager initWithButton:CGRectMake(40, bgView.height - 45, width, 30) text:@"否" font:14 textColor:XZRGB(0x999999) normalImg:nil highImg:nil selectedImg:nil];
    cancleBtn.backgroundColor = XZRGB(0xf5f5f5);
    cancleBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    cancleBtn.layer.masksToBounds = YES;
    cancleBtn.layer.cornerRadius = 15;
    [cancleBtn addTarget:self action:@selector(cancel) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:cancleBtn];
    
    UIButton *sureBtn = [UIManager initWithButton:CGRectMake(100+width, bgView.height - 45, width, 30) text:@"是" font:14 textColor:UIColor.whiteColor normalImg:nil highImg:nil selectedImg:nil];
    sureBtn.backgroundColor = XZRGB(0xAE4FFD);
    sureBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    sureBtn.layer.masksToBounds = YES;
    sureBtn.layer.cornerRadius = 15;
    [sureBtn addTarget:self action:@selector(sure) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:sureBtn];
    
    UIImageView *logo = [[UIImageView alloc] initWithFrame:CGRectMake((App_Frame_Width-200)/2, bgView.y-100, 200, 200)];
    logo.image = [UIImage imageNamed:@"newdetail_logo_guard"];
    [self addSubview:logo];
}

- (void)showWithGold:(NSString *)gold {
    NSString *content = [NSString stringWithFormat:@"是否愿意消费%@金币，购买1个守护符守护她", gold];
    NSMutableAttributedString *attributedAtr = [[NSMutableAttributedString alloc] initWithString:content];
    [attributedAtr addAttribute:NSForegroundColorAttributeName value:XZRGB(0xAE4FFD) range:NSMakeRange(6, gold.length)];
    [attributedAtr addAttribute:NSForegroundColorAttributeName value:XZRGB(0xAE4FFD) range:NSMakeRange(content.length-8, 1)];
    contentLabel.attributedText = attributedAtr;
    
    UIWindow *window = [[UIApplication sharedApplication] keyWindow];
    [window addSubview:self];
}

- (void)cancel {
    [self removeFromSuperview];
}

- (void)sure {
    [self removeFromSuperview];
    if (self.sureButtonClick) {
        self.sureButtonClick();
    }
}


@end

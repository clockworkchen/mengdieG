//
//  VIPPriceView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "VIPPriceView.h"
#import "ToolManager.h"

@implementation VIPPriceView
{
    UILabel *timeLabel;
    UILabel *priceLabel;
    UIImageView *tipV;
    UILabel *tipL;
}

#pragma mark - init
- (instancetype)initWithFrame:(CGRect)frame handle:(vipSetMealHandle *)handle {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.selected = NO;
        _vipHandle = handle;
        [self setSubViews];
    }
    return self;
}

#pragma mark - subViews
- (void)setSubViews {
    _mainBtn = [UIManager initWithButton:CGRectMake(8, 24, self.width-16, 32) text:@"" font:1 textColor:nil normalImg:nil highImg:nil selectedImg:nil];
    _mainBtn.backgroundColor = UIColor.whiteColor;
    _mainBtn.layer.masksToBounds = YES;
    _mainBtn.layer.cornerRadius = 3;
    _mainBtn.layer.borderWidth = 1;
    _mainBtn.layer.borderColor = XZRGB(0xf5f5f5).CGColor;
    [_mainBtn addTarget:self action:@selector(mainButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_mainBtn];
    
    timeLabel = [UIManager initWithLabel:CGRectMake(0, 0, _mainBtn.width/2, 30) text:_vipHandle.t_setmeal_name font:12 textColor:XZRGB(0x333333)];
    timeLabel.font = [UIFont boldSystemFontOfSize:12];
    [_mainBtn addSubview:timeLabel];
    
    NSString *price = [NSString stringWithFormat:@"￥%@", _vipHandle.t_money];
    priceLabel = [UIManager initWithLabel:CGRectMake(_mainBtn.width/2, 0, _mainBtn.width/2, 30) text:price font:12 textColor:XZRGB(0xff4646)];
    priceLabel.font = [UIFont boldSystemFontOfSize:12];
    [_mainBtn addSubview:priceLabel];
//    NSMutableAttributedString *attributedStr = [[NSMutableAttributedString alloc] initWithString:price];
//    [attributedStr addAttribute:NSFontAttributeName value:[UIFont boldSystemFontOfSize:8] range:NSMakeRange(0, 1)];
//    priceLabel.attributedText = attributedStr;
    
    if (_vipHandle.t_remarks.length > 0 && ![_vipHandle.t_remarks containsString:@"null"]) {
        NSString *t_remarks = _vipHandle.t_remarks;
        CGFloat width = [ToolManager getWidthWithText:t_remarks font:[UIFont systemFontOfSize:10]]+10;
        if (width > _mainBtn.width-10) {
            width = _mainBtn.width-10;
        }
        if (width < 55) {
            width = 55;
        }
        tipV = [[UIImageView alloc] initWithFrame:CGRectMake((_mainBtn.width-width)/2+8, 7, width, 25)];
        tipV.image = [UIImage imageNamed:@"vip_bg_tip"];
        [self addSubview:tipV];
        
        tipL = [UIManager initWithLabel:CGRectMake(0, 0, width, 20) text:t_remarks font:10 textColor:UIColor.whiteColor];
        [tipV addSubview:tipL];
    }
    
}

- (void)setSelected:(BOOL)selected {
    _selected = selected;
    if (selected) {
        _mainBtn.backgroundColor = XZRGB(0xfefbec);
        _mainBtn.layer.borderColor = XZRGB(0xfcca6b).CGColor;
    } else {
        _mainBtn.backgroundColor = UIColor.whiteColor;
        _mainBtn.layer.borderColor = XZRGB(0xf5f5f5).CGColor;
    }
}

#pragma mark - func
- (void)mainButtonClick {
    
}

@end

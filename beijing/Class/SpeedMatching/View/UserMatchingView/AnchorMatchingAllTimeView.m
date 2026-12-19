//
//  AnchorMatchingAllTimeView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/28.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "AnchorMatchingAllTimeView.h"

@implementation AnchorMatchingAllTimeView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    
    UIView *todayBgView = [[UIView alloc] initWithFrame:CGRectMake(-10, 50, 190, 30)];
    todayBgView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.4];
    todayBgView.layer.cornerRadius = 15;
    todayBgView.clipsToBounds = YES;
    [self addSubview:todayBgView];
    
    [todayBgView addSubview:self.todayTimeLb];
    
    UIView *monthBgView = [[UIView alloc] initWithFrame:CGRectMake(-10, 94, 190, 30)];
    monthBgView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.4];
    monthBgView.layer.cornerRadius = 15;
    monthBgView.clipsToBounds = YES;
    [self addSubview:monthBgView];
    
    [monthBgView addSubview:self.monthTimeLb];
    
}

- (UILabel *)todayTimeLb {
    if (!_todayTimeLb) {
        _todayTimeLb = [UIManager initWithLabel:CGRectMake(15, 0, 170, 30) text:nil font:14.0f textColor:[UIColor whiteColor]];
        _todayTimeLb.textAlignment = NSTextAlignmentLeft;
    }
    return _todayTimeLb;
}

- (UILabel *)monthTimeLb {
    if (!_monthTimeLb) {
        _monthTimeLb = [UIManager initWithLabel:CGRectMake(15, 0, 170, 30) text:nil font:14.0f textColor:[UIColor whiteColor]];
        _monthTimeLb.textAlignment = NSTextAlignmentLeft;
    }
    return _monthTimeLb;
}

@end

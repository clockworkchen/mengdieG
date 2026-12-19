//
//  UserMatchingInfoView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingInfoView.h"

@implementation UserMatchingInfoView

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
    [self addSubview:self.addressLb];
    
    [self addSubview:self.ageLb];
    
    [self addSubview:self.descLb];
    
    self.bottomLineView = [[UIView alloc] initWithFrame:CGRectMake(0, 54, App_Frame_Width, 1)];
    _bottomLineView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:.1];
    [self addSubview:_bottomLineView];
    
    [self addSubview:self.lineView];
}

- (void)initWithData:(UserMatchingAnchorModel *)model {
    _addressLb.text = model.t_city;
    _descLb.text = model.t_autograph;
    if (model.t_age == 0) {
        _ageLb.text = @"18岁";
    } else {
        _ageLb.text = [NSString stringWithFormat:@"%lu岁",(unsigned long)model.t_age];
    }
}


- (UILabel *)addressLb {
    if (!_addressLb) {
        _addressLb = [UIManager initWithLabel:CGRectMake(0, 0, App_Frame_Width/2-10, 20) text:@"" font:13.0f textColor:[UIColor whiteColor]];
        _addressLb.textAlignment = NSTextAlignmentRight;
    }
    return _addressLb;
}

- (UILabel *)ageLb {
    if (!_ageLb) {
        _ageLb = [UIManager initWithLabel:CGRectMake(App_Frame_Width/2+10, 0, App_Frame_Width/2-10, 20) text:@"" font:13.0f textColor:[UIColor whiteColor]];
        _ageLb.textAlignment = NSTextAlignmentLeft;
    }
    return _ageLb;
}

- (UILabel *)descLb {
    if (!_descLb) {
        _descLb = [UIManager initWithLabel:CGRectMake(0, 20, App_Frame_Width, 20) text:@"" font:13.0f textColor:[UIColor whiteColor]];
    }
    return _descLb;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] initWithFrame:CGRectMake(150, 54, App_Frame_Width-300, 1)];
        _lineView.backgroundColor = [UIColor whiteColor];
    }
    return _lineView;
}

@end

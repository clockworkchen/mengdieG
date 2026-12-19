//
//  UserMatchingPersonView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingPersonView.h"

@implementation UserMatchingPersonView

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
    //头像
    [self addSubview:self.iconImageView];
    //昵称
    [self addSubview:self.nickNameLb];
    //ID
    [self addSubview:self.numberLb];
    //关注按钮
    [self addSubview:self.followBtn];
}

- (void)initWithData:(UserMatchingAnchorModel *)model {
    
    _nickNameLb.text = model.t_nickName;
    _numberLb.text = [NSString stringWithFormat:@"ID:%lu",(unsigned long)model.t_idcard];
    [_iconImageView sd_setImageWithURL:[NSURL URLWithString:model.t_handImg] placeholderImage:[UIImage imageNamed:@"default"]];
    if (model.isFollow == 0) {
        [_followBtn setTitle:@"关注" forState:UIControlStateNormal];
    } else {
        [_followBtn setTitle:@"已关注" forState:UIControlStateNormal];
    }
}

- (UIImageView *)iconImageView {
    if (!_iconImageView) {
        _iconImageView = [[UIImageView alloc] initWithFrame:CGRectMake(15, 10, 40, 40)];
        _iconImageView.layer.cornerRadius = 20;
        _iconImageView.clipsToBounds = YES;
        _iconImageView.layer.borderWidth  = 1;
        _iconImageView.layer.borderColor  = [UIColor whiteColor].CGColor;
        _iconImageView.backgroundColor = [UIColor lightGrayColor];
    }
    return _iconImageView;
}

- (UILabel *)nickNameLb {
    if (!_nickNameLb) {
        _nickNameLb = [UIManager initWithLabel:CGRectMake(60, 10, 100, 20) text:@"昵称" font:14.0f textColor:[UIColor whiteColor]];
        _nickNameLb.textAlignment = NSTextAlignmentLeft;
    }
    return _nickNameLb;
}

- (UILabel *)numberLb {
    if (!_numberLb) {
        _numberLb = [UIManager initWithLabel:CGRectMake(60, 30, 100, 20) text:@"ID:" font:14.0f textColor:[UIColor whiteColor]];
        _numberLb.textAlignment = NSTextAlignmentLeft;
    }
    return _numberLb;
}

- (UIButton *)followBtn {
    if (!_followBtn) {
        _followBtn = [UIManager initWithButton:CGRectMake(170, 15, 55, 25) text:@"关注" font:13.0f textColor:[UIColor whiteColor] normalImg:nil highImg:nil selectedImg:nil];
        _followBtn.backgroundColor = XZRGB(0xAE4FFD);
        _followBtn.layer.cornerRadius = 12.5;
    }
    return _followBtn;
}

@end

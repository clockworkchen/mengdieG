//
//  BigLivingPeopleListMenuView.m
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingPeopleListMenuView.h"

@implementation BigLivingPeopleListMenuView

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
    
    self.backgroundColor = [UIColor whiteColor];
    
    NSArray *titleArray = @[@"贡献值",@"在线观众"];
    for (int i = 0; i < [titleArray count]; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(120*i, 0, 120, 50) text:titleArray[i] font:15.0f textColor:XZRGB(0x333333) normalImg:nil highImg:nil selectedImg:nil];
        btn.tag = i+100;
        [btn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
    }
    
    UIView *lineView = [[UIView alloc] initWithFrame:CGRectMake(0, self.height-1, self.width, 1)];
    lineView.backgroundColor = XZRGB(0xebebeb);
    [self addSubview:lineView];
    
    
}

- (void)setupSelectedBtnTag:(NSInteger)tag {
    UIButton *btn = [self viewWithTag:tag+100];
    btn.selected = YES;
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:20.0f];
    self.moveLineView.center = CGPointMake(btn.center.x, btn.center.y+24);
    [self addSubview:_moveLineView];
    _selectedBtn = btn;
}

- (void)clickedBtn:(UIButton *)btn {
    if (btn.tag != _selectedBtn.tag) {
        _selectedBtn.selected = NO;
        _selectedBtn.titleLabel.font = [UIFont systemFontOfSize:15.0f];
        btn.selected = YES;
        btn.titleLabel.font = [UIFont boldSystemFontOfSize:20.0f];
        [UIView animateWithDuration:.3 animations:^{
            self.moveLineView.center= CGPointMake(btn.center.x, btn.center.y+24);
        }];
        _selectedBtn = btn;
        
        if (_clickedMenuBtnBlock) {
            _clickedMenuBtnBlock(btn.tag-100);
        }
    }
}


- (UIView *)moveLineView {
    if (!_moveLineView) {
        _moveLineView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 3)];
        _moveLineView.backgroundColor = XZRGB(0xAE4FFD);
        _moveLineView.clipsToBounds = YES;
        _moveLineView.layer.cornerRadius = 1.5;
    }
    return _moveLineView;
}


@end

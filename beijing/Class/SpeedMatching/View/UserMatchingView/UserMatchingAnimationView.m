//
//  UserMatchingAnimationView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingAnimationView.h"

@implementation UserMatchingAnimationView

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
    self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:.1];
    self.layer.cornerRadius = 40;
    
    [self addSubview:self.animationImageView];
    
    [self addSubview:self.timeLb];
}

- (UIImageView *)animationImageView {
    if (!_animationImageView) {
        _animationImageView = [[UIImageView alloc] initWithFrame:CGRectMake(-5, -5, 90, 90)];
        _animationImageView.image = IChatUImage(@"Matching_animation");
    }
    return _animationImageView;
}

- (UILabel *)timeLb {
    if (!_timeLb) {
        _timeLb = [UIManager initWithLabel:CGRectMake(0, 0, 80, 80) text:@"5" font:40.0f textColor:[UIColor whiteColor]];
    }
    return _timeLb;
}


@end

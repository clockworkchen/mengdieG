//
//  UserMatchingActionView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingActionView.h"

@implementation UserMatchingActionView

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
    [self addSubview:self.refreshBtn];
    
    [self addSubview:self.videoBtn];
}

- (UIButton *)refreshBtn {
    if (!_refreshBtn) {
        _refreshBtn = [UIManager initWithButton:CGRectMake((App_Frame_Width-255)/2, 0, 60, 60) text:nil font:14.0f textColor:[UIColor whiteColor] normalImg:@"Matching_refresh" highImg:nil selectedImg:nil];
    }
    return _refreshBtn;
}

- (UIButton *)videoBtn {
    if (!_videoBtn) {
        _videoBtn = [UIManager initWithButton:CGRectMake((App_Frame_Width-255)/2+195, 0, 60, 60) text:nil font:14.0f textColor:[UIColor whiteColor] normalImg:@"Matching_video" highImg:nil selectedImg:nil];
    }
    return _videoBtn;
}

@end

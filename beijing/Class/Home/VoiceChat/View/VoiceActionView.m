//
//  VoiceActionView.m
//  beijing
//
//  Created by 刘森林 on 2020/3/19.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "VoiceActionView.h"

@implementation VoiceActionView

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
    
    NSArray *imageArray = @[@"Voice_jb",@"Voice_mute",@"Voice_voice",@"Voice_follow",@"Voice_gift",@"Voice_cz"];
    NSArray *titleArray = @[@"举报",@"静音",@"免提",@"关注",@"礼物",@"充值"];
    CGFloat widthX = (App_Frame_Width-76*3)/4;
    for (int i = 0; i < [titleArray count]; i++) {
        int j = i/3;
        int g = i-j*3;
        CGRect rect = CGRectMake(widthX*(g+1)+76*g, j*100, 76, 100);
        UIButton *btn = [UIManager initWithButton:rect text:titleArray[i] font:12.0f textColor:[UIColor whiteColor] normalImg:imageArray[i] highImg:nil selectedImg:nil];
        [btn setImagePosition:2 spacing:6];
        btn.tag = i;
        [btn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
        if (i == 1) {
            //静音
            self.muteBtn = btn;
            [btn setImage:IChatUImage(@"Voice_muted") forState:UIControlStateSelected];
        }
        if (i == 2) {
            //免提
            self.voiceBtn = btn;
            [btn setImage:IChatUImage(@"Voice_voiced") forState:UIControlStateSelected];
        }
        if (i == 3) {
            //关注
            self.followBtn = btn;
            [btn setImage:IChatUImage(@"Voice_follower") forState:UIControlStateSelected];
            [btn setTitle:@"已关注" forState:UIControlStateSelected];
            
        }
        
        [self addSubview:btn];
    }
    
}

- (void)clickedBtn:(UIButton *)btn {
    
    if (_delegate && [_delegate respondsToSelector:@selector(didSelectVoiceActionViewWithBtn:)]) {
        [_delegate didSelectVoiceActionViewWithBtn:btn.tag];
    }
}

@end

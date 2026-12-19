//
//  NewAnchorDetailBottomView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewAnchorDetailBottomView.h"
#import "UIButton+LXMImagePosition.h"

@implementation NewAnchorDetailBottomView

#pragma mark - init
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.layer.shadowOffset = CGSizeMake(0, 0);
        self.layer.shadowOpacity = 0.3;
        self.layer.shadowColor = UIColor.blackColor.CGColor;
        self.layer.shadowRadius = 6;
        [self setSubViews];
    }
    return self;
}

#pragma mark - UI
- (void)setSubViews {
    CGFloat width = App_Frame_Width/4;
    NSArray *imgArr = @[@"newdetail_btn_zh",@"newdetail_btn_chat", @"newdetail_btn_video", @"newdetail_btn_voice"];
    NSArray *titleArr = @[@"打招呼", @"私信", @"视频聊天", @"语音聊天"];
    for (int i = 0; i < imgArr.count; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(width*i, 0, width, 80) text:titleArr[i] font:15 textColor:XZRGB(0x3f3b48) normalImg:imgArr[i] highImg:nil selectedImg:nil];
        [btn setImagePosition:2 spacing:10];
        btn.tag = 1000+i;
        [btn addTarget:self action:@selector(bottomButtonClick:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
    }
}

#pragma mark - func
- (void)bottomButtonClick:(UIButton *)sender {
    NSInteger index = sender.tag-1000;
    if (self.bottomViewButtonClick) {
        self.bottomViewButtonClick(index);
    }
}




@end

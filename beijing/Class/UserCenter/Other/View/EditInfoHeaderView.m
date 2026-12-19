//
//  EditInfoHeaderView.m
//  beijing
//
//  Created by 黎 涛 on 2020/5/30.
//  Copyright © 2020 zhou last. All rights reserved.
//

// 暂时没用  在以前的那个地方直接改的
#import "EditInfoHeaderView.h"

@implementation EditInfoHeaderView
{
    UIScrollView *headScroll;
    UIButton *uploadBtn;
    CGFloat width;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        width = (App_Frame_Width-15*5)/4;
        [self setSubViews];
    }
    return self;
}

- (void)setSubViews {
    headScroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, self.width, self.height)];
    headScroll.bounces = NO;
    headScroll.contentSize = CGSizeMake(App_Frame_Width, self.height);
    [self addSubview:headScroll];
    
    for (int i = 0; i < 10; i ++) {
        UIImageView *coverImageView = [[UIImageView alloc] initWithFrame:CGRectMake(15+(width+15)*i, 15, width, width)];
        coverImageView.backgroundColor = UIColor.grayColor;
        coverImageView.layer.masksToBounds = YES;
        coverImageView.layer.cornerRadius = 3;
        coverImageView.userInteractionEnabled = YES;
        [headScroll addSubview:coverImageView];
        
        if (i == 0) {
            UILabel *mainCoverLabel = [UIManager initWithLabel:CGRectMake(0, width-15, width, 15) text:@"主封面" font:10 textColor:UIColor.whiteColor];
            mainCoverLabel.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.3];
            [coverImageView addSubview:mainCoverLabel];
            
        }
    }
}

- (void)setCoverData:(NSArray *)array {
    
}

- (void)coverImageViewClick:(UITapGestureRecognizer *)tap {
    
}


@end

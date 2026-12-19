//
//  UserMatchingTempView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingTempView.h"

@implementation UserMatchingTempView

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
    self.backgroundColor = [UIColor colorWithRed:254/255.0 green:41/255.0 blue:71/255.0 alpha:0.5];
    
    UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(15, 4, 17, 17)];
    imageView.image = IChatUImage(@"Matching_temp");
    [self addSubview:imageView];
    
    UILabel *lb = [UIManager initWithLabel:CGRectMake(40, 0, 280, 25) text:@"啊！被别人抢走了，下次手速要快哦！" font:12.0f textColor:[UIColor whiteColor]];
    lb.textAlignment = NSTextAlignmentLeft;
    [self addSubview:lb];
}

@end

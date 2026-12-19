//
//  SpeedMatchingCollectionViewCell.m
//  beijing
//
//  Created by yiliaogao on 2019/3/11.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "SpeedMatchingCollectionViewCell.h"

@implementation SpeedMatchingCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    
    self.imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 5, self.width, self.height-7)];
    _imageView.clipsToBounds = YES;
    _imageView.layer.cornerRadius = 5.0f;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
    _imageView.image = IChatUImage(@"HomePage_meinv1");
    [self.contentView addSubview:_imageView];
    
    UIImageView *tipImageView = [[UIImageView alloc] initWithFrame:CGRectMake(5, 5, 63, 29)];
    tipImageView.image = IChatUImage(@"HomePgae_tip_bg");
    [_imageView addSubview:tipImageView];
    
    UILabel *tipLb = [UIManager initWithLabel:CGRectMake(0, -2, 63, 29) text:@"速配" font:14.0f textColor:[UIColor whiteColor]];
    tipLb.font = [UIFont boldSystemFontOfSize:14.0f];
    [tipImageView addSubview:tipLb];
    
    UIImageView *bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, self.height-110, self.width, 110)];
    bgImageView.image = IChatUImage(@"HomePgae_speed_bg");
    bgImageView.clipsToBounds = YES;
    [_imageView addSubview:bgImageView];
    
    UILabel *lb = [UIManager initWithLabel:CGRectMake(5, self.height-40, self.width-10, 30) text:@"视频配对，缘分面对面" font:14.0f textColor:[UIColor whiteColor]];
    bgImageView.clipsToBounds = YES;
    lb.font = [UIFont boldSystemFontOfSize:14.0f];
    lb.textAlignment = NSTextAlignmentLeft;
    [_imageView addSubview:lb];
    
    _timeCount = 3;
    
}

- (void)startGCDTimer {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timeCount = 3;
    }
    WEAKSELF
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(self.timer, dispatch_walltime(NULL, 0), 1.0 * NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(self.timer, ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakSelf.timeCount == 0) {
                NSInteger index = arc4random_uniform(9);
                NSString *imageName = [NSString stringWithFormat:@"HomePage_meinv%ld",index+1];
                weakSelf.imageView.image = IChatUImage(imageName);
                weakSelf.imageView.alpha = 0.0;
                [UIView animateWithDuration:.5 animations:^{
                    weakSelf.imageView.alpha = 1.0;
                }];
                weakSelf.timeCount = 3;
            } else {
                weakSelf.timeCount --;
            }
        });
    });
    dispatch_resume(self.timer);
}

@end

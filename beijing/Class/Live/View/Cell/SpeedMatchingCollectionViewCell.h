//
//  SpeedMatchingCollectionViewCell.h
//  beijing
//
//  Created by yiliaogao on 2019/3/11.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface SpeedMatchingCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView   *imageView;

@property (nonatomic, copy) NSArray *imageArray;

@property (nonatomic, strong) dispatch_source_t timer;

@property (nonatomic, assign) NSInteger     timeCount;

- (void)startGCDTimer;

@end

NS_ASSUME_NONNULL_END

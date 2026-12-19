//
//  BigLiveCollectionViewCell.h
//  beijing
//
//  Created by yiliaogao on 2019/4/18.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BaseView.h"
#import "BigLivingListModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLiveCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView   *imageView;

@property (nonatomic, strong) UILabel       *nickNameLb;

@property (nonatomic, strong) UILabel       *numberLb;

@property (nonatomic, strong) UIView        *livingBgView;


- (void)initWithData:(BigLivingListModel *)model;

@end

NS_ASSUME_NONNULL_END

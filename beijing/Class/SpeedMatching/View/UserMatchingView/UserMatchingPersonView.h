//
//  UserMatchingPersonView.h
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "UserMatchingAnchorModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface UserMatchingPersonView : BaseView

@property (nonatomic, strong) UIImageView   *iconImageView;
@property (nonatomic, strong) UILabel   *nickNameLb;
@property (nonatomic, strong) UILabel   *numberLb;
@property (nonatomic, strong) UIButton  *followBtn;

- (void)initWithData:(UserMatchingAnchorModel *)model;

@end

NS_ASSUME_NONNULL_END

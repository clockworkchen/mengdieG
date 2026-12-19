//
//  UserMatchingInfoView.h
//  beijing
//
//  Created by yiliaogao on 2019/2/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "UserMatchingAnchorModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface UserMatchingInfoView : BaseView

@property (nonatomic, strong) UILabel   *addressLb;

@property (nonatomic, strong) UILabel   *ageLb;

@property (nonatomic, strong) UILabel   *descLb;

@property (nonatomic, strong) UIView    *bottomLineView;

@property (nonatomic, strong) UIView    *lineView;

- (void)initWithData:(UserMatchingAnchorModel *)model;

@end

NS_ASSUME_NONNULL_END

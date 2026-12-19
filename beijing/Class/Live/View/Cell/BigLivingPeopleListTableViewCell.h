//
//  BigLivingPeopleListTableViewCell.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "SLBaseTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingPeopleListTableViewCell : SLBaseTableViewCell

@property (nonatomic, strong) UILabel   *numberLb;

@property (nonatomic, strong) UIImageView   *iconImageView;

@property (nonatomic, strong) UILabel   *nickNameLb;

@property (nonatomic, strong) UILabel   *lvLb;

@property (nonatomic, strong) UIImageView   *lvImageView;

@property (nonatomic, strong) UIImageView   *vipImageView;

@property (nonatomic, strong) UILabel   *moneyLb;

@property (nonatomic, strong) UIView    *bgView;

@end

NS_ASSUME_NONNULL_END

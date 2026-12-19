//
//  BigLivingInfoView.h
//  beijing
//
//  Created by yiliaogao on 2019/4/23.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"

@protocol BigLivingInfoViewDelegate <NSObject>

- (void)didSelectBigLivingInfoViewWithBtn:(NSInteger)btnTag userId:(NSInteger)userId;

@end

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingInfoView : BaseView

@property (nonatomic, strong) NSDictionary *userInfo;

@property (nonatomic, strong) UIImageView *imageView;

@property (nonatomic, strong) UILabel   *nickNameLb;

@property (nonatomic, strong) UILabel   *ageLb;

@property (nonatomic, strong) UILabel   *zhiyeLb;

@property (nonatomic, strong) UILabel   *idLb;

@property (nonatomic, strong) UILabel   *cityLb;

@property (nonatomic, strong) UILabel   *descLb;

@property (nonatomic, strong) UILabel   *fansLb;

@property (nonatomic, strong) UILabel   *followLb;

@property (nonatomic, strong) UILabel   *moneyLb;

@property (nonatomic, weak) id<BigLivingInfoViewDelegate> delegate;

- (void)setupUI:(NSDictionary *)dic;


@end

NS_ASSUME_NONNULL_END

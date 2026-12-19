//
//  VIPPriceView.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "vipSetMealHandle.h"

NS_ASSUME_NONNULL_BEGIN

@interface VIPPriceView : BaseView

@property (nonatomic, assign) BOOL selected;
@property (nonatomic, strong) vipSetMealHandle *vipHandle;
@property (nonatomic, strong) UIButton *mainBtn;;

- (instancetype)initWithFrame:(CGRect)frame handle:(vipSetMealHandle *)handle;

@end

NS_ASSUME_NONNULL_END

//
//  VIPRechargeViewController.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface VIPRechargeViewController : BaseViewController

@property (nonatomic, assign) int selectedType;
@property (nonatomic, copy) NSString *vipEndTime;
@property (nonatomic, copy) NSString *svipEndTime;

@end

NS_ASSUME_NONNULL_END

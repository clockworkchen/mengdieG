//
//  VIPSVIPView.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface VIPSVIPView : BaseView

@property (nonatomic, strong) NSArray *payList;
@property (nonatomic, copy) void (^payButtonClick)(int payHandleId);
@property (nonatomic, copy) NSString *endTime;

//0 vip     1 svip
- (instancetype)initWithFrame:(CGRect)frame Type:(int)type;
- (void)setPayListViewData:(NSArray *)array;


@end

NS_ASSUME_NONNULL_END

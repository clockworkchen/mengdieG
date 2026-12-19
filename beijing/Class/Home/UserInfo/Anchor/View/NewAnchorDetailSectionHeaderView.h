//
//  NewAnchorDetailSectionHeaderView.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "godnessInfoHandle.h"

NS_ASSUME_NONNULL_BEGIN

@interface NewAnchorDetailSectionHeaderView : BaseView

@property (nonatomic, strong) godnessInfoHandle *infoHandle;

@property (nonatomic, copy) void (^followButtonClickBlock)(bool isFollow);
@property (nonatomic, copy) void (^guardButtonClick)(void);
@property (nonatomic, strong) UIView *bgView;

@end

NS_ASSUME_NONNULL_END

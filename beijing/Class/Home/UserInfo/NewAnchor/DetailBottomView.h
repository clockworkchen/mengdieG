//
//  DetailBottomView.h
//  beijing
//
//  Created by 黎 涛 on 2020/6/4.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "godnessInfoHandle.h"

NS_ASSUME_NONNULL_BEGIN

@interface DetailBottomView : BaseView

@property (nonatomic, assign) NSInteger anchorId;
@property (nonatomic, strong) godnessInfoHandle *infoHandle;

@end

NS_ASSUME_NONNULL_END

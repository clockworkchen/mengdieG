//
//  GuardAlertView.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/15.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface GuardAlertView : BaseView

@property (nonatomic, copy) void(^sureButtonClick)(void);

- (void)showWithGold:(NSString*)gold;

@end

NS_ASSUME_NONNULL_END

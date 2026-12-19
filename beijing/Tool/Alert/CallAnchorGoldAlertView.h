//
//  CallAnchorGoldAlertView.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/16.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface CallAnchorGoldAlertView : BaseView

@property (nonatomic, copy) void (^sureButtonClick)(void);

//0语音     1视频
- (instancetype)initWithType:(int)type price:(NSString *)price;

@end

NS_ASSUME_NONNULL_END

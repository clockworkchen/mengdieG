//
//  VoiceVipAlertView.h
//  beijing
//
//  Created by 黎 涛 on 2019/11/18.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface VoiceVipAlertView : BaseView

@property (nonatomic, assign) BOOL isSvip;

- (void)show;

- (void)showWithContent:(NSString *)content;

@end

NS_ASSUME_NONNULL_END

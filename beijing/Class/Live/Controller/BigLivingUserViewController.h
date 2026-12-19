//
//  BigLivingUserViewController.h
//  beijing
//
//  Created by yiliaogao on 2019/4/23.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingUserViewController : BaseViewController

@property (nonatomic, assign) NSInteger         roomId;

@property (nonatomic, assign) NSInteger         chatRoomId;

@property (nonatomic, assign) NSInteger         anthorId;

- (void)postDataLogoutRoom;

@end

NS_ASSUME_NONNULL_END

//
//  BigLivingPeopleListMenuView.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingPeopleListMenuView : BaseView

@property (nonatomic, strong) UIButton  *selectedBtn;

@property (nonatomic, strong) UIView    *moveLineView;

@property (nonatomic, copy) void(^clickedMenuBtnBlock)(NSInteger btnTag);

- (void)setupSelectedBtnTag:(NSInteger)tag;

@end

NS_ASSUME_NONNULL_END

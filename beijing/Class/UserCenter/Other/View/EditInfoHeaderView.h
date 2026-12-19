//
//  EditInfoHeaderView.h
//  beijing
//
//  Created by 黎 涛 on 2020/5/30.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface EditInfoHeaderView : BaseView

@property (nonatomic, strong) NSMutableArray *covers;

- (void)setCoverData:(NSArray *)array;

@end

NS_ASSUME_NONNULL_END

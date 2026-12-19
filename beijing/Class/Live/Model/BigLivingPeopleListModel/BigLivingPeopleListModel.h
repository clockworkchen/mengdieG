//
//  BigLivingPeopleListModel.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "SLBaseListModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingPeopleListModel : SLBaseListModel

@property (nonatomic, assign) NSInteger t_id;

@property (nonatomic, assign) NSInteger t_is_vip;

@property (nonatomic, assign) NSInteger goldfiles;

@property (nonatomic, assign) NSInteger grade;

@property (nonatomic, assign) NSInteger total;

@property (nonatomic, assign) NSInteger index;

@property (nonatomic, assign) NSInteger type;

@property (nonatomic, copy) NSString    *t_nickName;

@property (nonatomic, copy) NSString    *t_handImg;




@end

NS_ASSUME_NONNULL_END

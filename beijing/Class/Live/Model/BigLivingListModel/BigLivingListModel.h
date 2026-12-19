//
//  BigLivingListModel.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "SLBaseListModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingListModel : SLBaseListModel

@property (nonatomic, assign) NSInteger t_user_id;

@property (nonatomic, assign) NSInteger t_is_debut;

@property (nonatomic, assign) NSInteger t_room_id;

@property (nonatomic, assign) NSInteger t_chat_room_id;

@property (nonatomic, assign) NSInteger viewerCount;

@property (nonatomic, copy) NSString    *t_cover_img;

@property (nonatomic, copy) NSString    *t_nickName;

@end

NS_ASSUME_NONNULL_END

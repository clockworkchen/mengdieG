//
//  NewDetailLXFSTableViewCell.h
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "godnessInfoHandle.h"


NS_ASSUME_NONNULL_BEGIN

@interface NewDetailLXFSTableViewCell : UITableViewCell

@property (nonatomic, copy) void(^contectButtonClick)(NSInteger index);
@property (nonatomic, strong) godnessInfoHandle *infoHandle;

@end

NS_ASSUME_NONNULL_END

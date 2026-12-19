//
//  DetailInfoView.h
//  beijing
//
//  Created by 黎 涛 on 2020/6/4.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "JXPageListView.h"
#import "godnessInfoHandle.h"

NS_ASSUME_NONNULL_BEGIN

@interface DetailInfoView : BaseView<JXPageListViewListDelegate, UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, assign) NSInteger anthorId;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) godnessInfoHandle *infoHandle;
@property (nonatomic, strong) NSArray *userCommetList;


@end

NS_ASSUME_NONNULL_END

//
//  BigLivingPeopleListViewController.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "SLBaseTableViewController.h"

#import "BigLivingPeopleListMenuView.h"
#import "BigLivingPeopleListTableViewDataSource.h"

@protocol BigLivingPeopleListViewControllerDelegate <NSObject>

- (void)didSelectTableCellWithUser:(NSInteger)userId;

@end

NS_ASSUME_NONNULL_BEGIN

@interface BigLivingPeopleListViewController : SLBaseTableViewController

@property (nonatomic, strong) BigLivingPeopleListMenuView *menuView;

@property (nonatomic, assign) NSInteger         moneyPeopleListPage;

@property (nonatomic, assign) NSInteger         onlinePeopleListPage;

@property (nonatomic, strong) NSMutableArray    *moneyPeopleListArray;

@property (nonatomic, strong) NSMutableArray    *onlinePeopleListArray;

@property (nonatomic, assign) NSInteger         anthorId;

@property (nonatomic, weak) id<BigLivingPeopleListViewControllerDelegate> delegate;

- (void)getDataWithMoneyPeopleList;

- (void)getDataWithOnlinePeopleList;

@end

NS_ASSUME_NONNULL_END

//
//  BigLivingPeopleListViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingPeopleListViewController.h"


@interface BigLivingPeopleListViewController ()


@end

@implementation BigLivingPeopleListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupUI];
}

#pragma mark -- UI
- (void)setupUI {
    
    self.menuView = [[BigLivingPeopleListMenuView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-420, App_Frame_Width, 50)];
    WEAKSELF
    _menuView.clickedMenuBtnBlock = ^(NSInteger btnTag) {
        if (btnTag == 0) {
            [weakSelf getDataWithMoneyPeopleList];
        } else {
            [weakSelf getDataWithOnlinePeopleList];
        }
    };
    
    [self.view addSubview:_menuView];
    
    self.tableViewCellSeparatorStyle = UITableViewCellSeparatorStyleNone;
    self.bNeedLoadMoreAction = YES;
    
    [self createTableView];
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height-420)];
    bgView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:bgView];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickedView)];
    [bgView addGestureRecognizer:tap];
    
}

- (void)clickedView {
    self.view.hidden = YES;
}

- (void)initTableDatasource {
    
    self.dataSource = [[BigLivingPeopleListTableViewDataSource alloc] initWithCellBlock:nil];
    
    self.baseTableView.dataSource = self.dataSource;
    self.baseTableView.tableFooterView = [UIView new];
    
    
    [self setupTableFrame];
    
    self.moneyPeopleListArray = [NSMutableArray new];
    self.onlinePeopleListArray= [NSMutableArray new];
    
    self.dataSource.sections = [NSMutableArray new];
    SLTableViewSectionModel *secModel = [SLTableViewSectionModel new];
    [self.dataSource.sections addObject:secModel];
    
}

- (void)setupTableFrame {
    if (@available(iOS 11.0, *)) {
        self.baseTableView.contentInset = UIEdgeInsetsMake(0,0,0,0);
    }
    self.baseTableView.y = APP_Frame_Height-370;
    self.baseTableView.height = 370;
}

- (void)loadMoreData {
    if (_menuView.selectedBtn.tag == 0) {
        _moneyPeopleListPage ++;
        [self getDataWithMoneyPeopleList];
    } else {
        _onlinePeopleListPage ++;
        [self getDataWithOnlinePeopleList];
    }
}


- (void)getDataWithMoneyPeopleList {
//    self.baseTableView.tableFooterView = self.loadMoreView;
    SLTableViewSectionModel *secModel = [self.dataSource.sections firstObject];
    
    if ([_moneyPeopleListArray count] > 0 && _moneyPeopleListPage == 1) {
        [secModel.listModels removeAllObjects];
        [secModel.listModels addObjectsFromArray:_moneyPeopleListArray];
        [self.baseTableView reloadData];
    } else {
        if (_moneyPeopleListPage > 1) {
            [self.loadMoreView startLoadMore];
        }
        [YLNetworkInterface getBigContributionList:_anthorId page:_moneyPeopleListPage block:^(NSMutableArray *listArray) {
            if (self.moneyPeopleListPage == 1) {
                [secModel.listModels removeAllObjects];
            }
            if ([listArray count] < 10) {
                self.baseTableView.tableFooterView = [UIView new];
            }
            if (self.moneyPeopleListPage > 1) {
                [self.loadMoreView stopLoadMore];
            }
            [self.moneyPeopleListArray addObjectsFromArray:listArray];
            [secModel.listModels addObjectsFromArray:self.moneyPeopleListArray];
            [self.baseTableView reloadData];
        }];
    }
    
    
}

- (void)getDataWithOnlinePeopleList {
//    self.baseTableView.tableFooterView = self.loadMoreView;
    SLTableViewSectionModel *secModel = [self.dataSource.sections firstObject];
    
    if ([_onlinePeopleListArray count] > 0 && _onlinePeopleListPage == 1) {
        [secModel.listModels removeAllObjects];
        [secModel.listModels addObjectsFromArray:_onlinePeopleListArray];
        [self.baseTableView reloadData];
    } else {
        if (_onlinePeopleListPage > 1) {
            [self.loadMoreView startLoadMore];
        }
        [YLNetworkInterface getBigUserList:_anthorId page:_onlinePeopleListPage block:^(NSMutableArray *listArray) {
            if (self.onlinePeopleListPage == 1) {
                [secModel.listModels removeAllObjects];
            }
            if ([listArray count] < 10) {
                self.baseTableView.tableFooterView = [UIView new];
            }
            if (self.onlinePeopleListPage > 1) {
                [self.loadMoreView stopLoadMore];
            }
            [self.onlinePeopleListArray addObjectsFromArray:listArray];
            [secModel.listModels addObjectsFromArray:self.onlinePeopleListArray];
            [self.baseTableView reloadData];
        }];
    }
}

- (void)clickedTableCell:(SLBaseListModel *)listModel {
    BigLivingPeopleListModel *model = (BigLivingPeopleListModel *)listModel;
    if (_delegate && [_delegate respondsToSelector:@selector(didSelectTableCellWithUser:)]) {
        [_delegate didSelectTableCellWithUser:model.t_id];
        [self clickedView];
    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end

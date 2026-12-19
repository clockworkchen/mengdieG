//
//  DetailViewController.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/4.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "DetailViewController.h"

#import "DetailHeaderView.h"
#import "DetailInfoView.h"
#import "DetailVideoView.h"
#import "DetailDynamicView.h"
#import "DetailBottomView.h"
#import "NewDetailYWQMTableViewCell.h"
#import "NewDetailWDLWTableViewCell.h"
#import "YLCloseListController.h"
#import "YLGiftCabinetController.h"
#import "AnthorDetailNavigationBarView.h"
#import <MJRefresh.h>
#import "JsonToModelTool.h"
#import "ShareManager.h"
#import "YLReportController.h"

@interface DetailViewController ()<JXPageListViewDelegate, UITableViewDataSource, UITableViewDelegate>
{
    DetailHeaderView *headerView;
    NSArray <UIView<JXPageListViewListDelegate> *> *listViewArray;
    DetailInfoView *infoView;
    DetailVideoView *videoView;
    DetailVideoView *photoView;
    DetailDynamicView *dynamicView;
    NSMutableArray *nearPersonList;
    NSMutableArray *giftList;
    NSInteger videoPage;
    NSInteger photoPage;
    NSInteger dynamicPage;
    DetailBottomView *bottomView;
}
@property (nonatomic, strong) AnthorDetailNavigationBarView *anthorDetailNavigationBarView;
@property (nonatomic, strong) godnessInfoHandle *infoHandle;

@end

@implementation DetailViewController

#pragma mark - vc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    nearPersonList = [NSMutableArray array];
    giftList = [NSMutableArray array];
    [self setSubViews];
    [self requestAnchorDetailData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
}

#pragma mark - subViews
- (void)setSubViews {
    [self setInfoView];
    [self setVideoView];
    [self setPhotoView];
    [self setDynamicView];
    [self setPageListView];
    [self setMainTableView];
    [self setNav];
    [self setBottomView];
}

- (void)setPageListView {
    listViewArray = @[infoView, videoView, photoView, dynamicView];
    
    _pageListView = [[JXPageListView alloc] initWithDelegate:self];
    _pageListView.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height-SafeAreaBottomHeight);
    [self.view addSubview:_pageListView];
    
    // 设置中间悬浮视图的一些属性
    _pageListView.pinCategoryViewVerticalOffset = SafeAreaTopHeight-20;
    _pageListView.pinCategoryViewHeight = 54; //中间悬浮视图的高度
    _pageListView.pinCategoryView.titles = @[@"资料", @"视频", @"照片", @"动态"]; //中间悬浮视图的title
    _pageListView.pinCategoryView.titleColor = XZRGB(0x999999); //默认title颜色
    _pageListView.pinCategoryView.titleFont = [UIFont systemFontOfSize:15]; //默认title字体
    _pageListView.pinCategoryView.titleSelectedColor = XZRGB(0x333333); //选中title颜色
    _pageListView.pinCategoryView.titleSelectedFont = [UIFont boldSystemFontOfSize:18]; //选中title字体
    _pageListView.pinCategoryView.cellWidth = 60; //title的宽度
    _pageListView.pinCategoryView.contentEdgeInsetLeft = 10; //左边的间隙
    _pageListView.pinCategoryView.cellSpacing = 5; //title之间的间隙
    _pageListView.pinCategoryView.averageCellSpacingEnabled = NO; //是否将title均分放入视图
    _pageListView.pinCategoryView.titleLabelZoomScrollGradientEnabled = NO; //滑动的时候
    
}
- (void)setInfoView {
    infoView = [[DetailInfoView alloc] init];
    infoView.anthorId = self.anthorId;
}


- (void)setVideoView {
    videoPage = 1;
    videoView = [[DetailVideoView alloc] init];
    videoView.anchorId = self.anthorId;
    videoView.collectionView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        self->videoPage ++;
        [self getAnchorVideo];
    }];
}

- (void)setPhotoView {
    photoPage = 1;
    photoView = [[DetailVideoView alloc] init];
    photoView.anchorId = self.anthorId;
    photoView.collectionView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        self->photoPage ++;
        [self getAnchorPhoto];
    }];
}

- (void)setDynamicView {
    WEAKSELF;
    dynamicPage = 1;
    dynamicView = [[DetailDynamicView alloc] init];
    dynamicView.anthorId = self.anthorId;
    dynamicView.tableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [weakSelf requestDynamicIsRefresh:NO];
    }];
}

- (void)setMainTableView {
    _pageListView.mainTableView.dataSource = self;
    _pageListView.mainTableView.delegate = self;
    _pageListView.mainTableView.scrollsToTop = NO;
    if (@available(iOS 11.0, *)) {
        _pageListView.mainTableView.contentInset = UIEdgeInsetsMake(SafeAreaTopHeight,0,0,0);
        _pageListView.mainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        _pageListView.mainTableView.scrollIndicatorInsets = _pageListView.mainTableView.contentInset;
        _pageListView.mainTableView.estimatedRowHeight = 0;
        _pageListView.mainTableView.estimatedSectionHeaderHeight = 0;
        _pageListView.mainTableView.estimatedSectionFooterHeight = 0;
    }
    _pageListView.mainTableView.bounces = NO;
    _pageListView.mainTableView.showsVerticalScrollIndicator = NO;
    _pageListView.mainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [_pageListView.mainTableView registerClass:[NewDetailYWQMTableViewCell class] forCellReuseIdentifier:@"ywqmCell"];
    [_pageListView.mainTableView registerClass:[NewDetailWDLWTableViewCell class] forCellReuseIdentifier:@"wdlwCell"];
    
    headerView = [[DetailHeaderView alloc] init];
    WEAKSELF;
    headerView.followButtonClickBlock = ^(bool isFollow) {
        weakSelf.infoHandle.isFollow = isFollow;
    };
    _pageListView.mainTableView.tableHeaderView = headerView;
}

- (void)setNav {
    _anthorDetailNavigationBarView = [[AnthorDetailNavigationBarView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, SafeAreaTopHeight)];
    _anthorDetailNavigationBarView.nickNameLb.text = @"个人资料";
    [_anthorDetailNavigationBarView.moreBtn addTarget:self action:@selector(clickedMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_anthorDetailNavigationBarView];
}

- (void)setBottomView {
    bottomView = [[DetailBottomView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-SafeAreaBottomHeight, App_Frame_Width, SafeAreaBottomHeight)];
    bottomView.anchorId = self.anthorId;
    [self.view addSubview:bottomView];
}

#pragma mark - net
- (void)requestAnchorDetailData {
    [self requestUserInfo];
    [self getAnchorVideo];
    [self getAnchorPhoto];
    [self requestDynamicIsRefresh:YES];
    [self getGiftList];
    [self getUserComment];
}

- (void)requestUserInfo {
    [YLNetworkInterface getGodnessUserData:[YLUserDefault userDefault].t_id coverUserId:(int)_anthorId block:^(godnessInfoHandle *handle) {
        self.infoHandle = handle;
        self->headerView.infoHandle = handle;
//        self.anthorDetailNavigationBarView.infoHandle = handle;
        self.anthorDetailNavigationBarView.nickNameLb.text = handle.t_nickName;
        self->bottomView.infoHandle = handle;
        self->infoView.infoHandle = handle;
        [self->infoView.tableView reloadData];
    }];
}

- (void)getAnchorVideo {
    [SVProgressHUD show];
    [YLNetworkInterface requestAnchorPhotoOrVideoWithAnchorId:(int)_anthorId type:1 page:(int)videoPage success:^(NSArray *listArray) {
        [SVProgressHUD dismiss];
        [self->videoView.collectionView.mj_footer endRefreshing];
        if (listArray == nil) {
            self->videoPage --;
            return ;
        }
        if (self->videoPage == 1) {
            self->videoView.dataArray = [NSMutableArray arrayWithArray:listArray];
        } else {
            [self->videoView.dataArray addObjectsFromArray:listArray];
        }
        if ([listArray count] < 10) {
            self->videoView.collectionView.mj_footer.state = MJRefreshStateNoMoreData;
            [self->videoView.collectionView.mj_footer endRefreshingWithNoMoreData];
        }
        
        [self->videoView.collectionView reloadData];
    } fail:^{
        [SVProgressHUD dismiss];
        [self->videoView.collectionView.mj_footer endRefreshing];
    }];
}

- (void)getAnchorPhoto {
    [SVProgressHUD show];
    [YLNetworkInterface requestAnchorPhotoOrVideoWithAnchorId:(int)_anthorId type:0 page:(int)videoPage success:^(NSArray *listArray) {
        [SVProgressHUD dismiss];
        [self->photoView.collectionView.mj_footer endRefreshing];
        if (listArray == nil) {
            self->photoPage --;
            return ;
        }
        if (self->photoPage == 1) {
            self->photoView.dataArray = [NSMutableArray arrayWithArray:listArray];
        } else {
            [self->photoView.dataArray addObjectsFromArray:listArray];
        }
        if ([listArray count] < 10) {
            self->photoView.collectionView.mj_footer.state = MJRefreshStateNoMoreData;
            [self->photoView.collectionView.mj_footer endRefreshingWithNoMoreData];
        }
        
        [self->photoView.collectionView reloadData];
    } fail:^{
        [SVProgressHUD dismiss];
        [self->photoView.collectionView.mj_footer endRefreshing];
    }];
}

- (void)requestDynamicIsRefresh:(BOOL)isRefresh {
    if (isRefresh == YES) {
        dynamicPage = 1;
    } else {
        dynamicPage ++;
    }
    [YLNetworkInterface getPriDynamicList:[YLUserDefault userDefault].t_id coverUserId:self.anthorId page:dynamicPage reqType:0 block:^(NSMutableArray *listArray) {
        [self->dynamicView.tableView.mj_footer endRefreshing];
        if (listArray == nil) {
            self->dynamicPage --;
            return ;
        }
        BOOL isSelf = NO;
        if (self.anthorId == [YLUserDefault userDefault].t_id) {
            isSelf = YES;
        }
        NSArray *modelArray = [JsonToModelTool DetailDynamicListJsonToModelWithJsonArray:listArray isMine:isSelf];
        if (self->dynamicPage == 1) {
            self->dynamicView.dataArray = [NSMutableArray arrayWithArray:modelArray];
        } else {
            [self->dynamicView.dataArray addObjectsFromArray:modelArray];
        }
        if ([listArray count] < 10) {
            self->dynamicView.tableView.mj_footer.state = MJRefreshStateNoMoreData;
            [self->dynamicView.tableView.mj_footer endRefreshingWithNoMoreData];
        }
        
        [self->dynamicView.tableView reloadData];
    }];
}

- (void)getGiftList {
    [YLNetworkInterface getIntimateAndGift:(int)_anthorId block:^(NSArray *intimates, NSArray *gifts) {
        self->nearPersonList = [NSMutableArray arrayWithArray:intimates];
        self->giftList = [NSMutableArray arrayWithArray:gifts];
        NSIndexPath *indexPath0 = [NSIndexPath indexPathForRow:0 inSection:0];
        NSIndexPath *indexPath1 = [NSIndexPath indexPathForRow:1 inSection:0];
        [self.pageListView.mainTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath0, indexPath1, nil] withRowAnimation:UITableViewRowAnimationNone];
    }];
}

- (void)getUserComment {
    [YLNetworkInterface getEvaluationList:(int)_anthorId block:^(NSMutableArray *listArray) {
        if ([listArray count] > 0) {
            self->infoView.userCommetList = listArray;
            [self->infoView.tableView reloadData];
        }
    }];
}

#pragma mark - JXPageViewDelegate
- (NSArray<UIView<JXPageListViewListDelegate> *> *)listViewsInPageListView:(JXPageListView *)pageListView {
    return listViewArray;
}

- (void)pinCategoryView:(JXCategoryBaseView *)pinCategoryView didSelectedItemAtIndex:(NSInteger)index {
    self.navigationController.interactivePopGestureRecognizer.enabled = (index == 0);
}

#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        NewDetailYWQMTableViewCell *ywqmCell = [tableView dequeueReusableCellWithIdentifier:@"ywqmCell"];
        ywqmCell.nearArray = nearPersonList;
        return ywqmCell;
    } else if (indexPath.row == 1) {
        NewDetailWDLWTableViewCell *wdlwCell = [tableView dequeueReusableCellWithIdentifier:@"wdlwCell"];
        if (_infoHandle.t_role == 1) {
            wdlwCell.cellTitle = @"收到的礼物";
        } else {
            wdlwCell.cellTitle = @"送出的礼物";
        }
        wdlwCell.giftArray = giftList;
        return wdlwCell;
    }
    return [_pageListView listContainerCellForRowAtIndexPath:indexPath];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0 || indexPath.row == 1) {
        return 90;
    }
    return [_pageListView listContainerCellHeight];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        //亲密
        UIViewController *nowVC = [SLHelper getCurrentVC];
        YLCloseListController *closeListVC  = [YLCloseListController new];
        closeListVC.title = @"亲密榜";
        closeListVC.godId = (int)_anthorId;
        [nowVC.navigationController pushViewController:closeListVC animated:YES];
    } else if (indexPath.row == 1) {
        //礼物
        UIViewController *nowVC = [SLHelper getCurrentVC];
        YLGiftCabinetController *giftCabinetVC = [YLGiftCabinetController new];
        giftCabinetVC.title = @"礼物柜";
        giftCabinetVC.godId = (int)_anthorId;
        [nowVC.navigationController pushViewController:giftCabinetVC animated:YES];
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    [_pageListView mainTableViewDidScroll:scrollView];
    
    CGFloat offsetY = scrollView.contentOffset.y;
    if (offsetY >= 50) {
        _pageListView.mainTableView.contentInset = UIEdgeInsetsMake(SafeAreaTopHeight, 0, 0, 0);
    } else {
        _pageListView.mainTableView.contentInset = UIEdgeInsetsZero;
    }
    if (offsetY > 0) {
        CGFloat alpha = offsetY/(App_Frame_Width*0.9-SafeAreaTopHeight);

        _anthorDetailNavigationBarView.bgView.alpha = alpha;
        [_anthorDetailNavigationBarView.moreBtn setImage:IChatUImage(@"AnthorDetail_more_black") forState:UIControlStateNormal];
        [_anthorDetailNavigationBarView.backBtn setImage:IChatUImage(@"AnthorDetail_back_black") forState:UIControlStateNormal];
    } else {
        _anthorDetailNavigationBarView.bgView.alpha = 0;
        [_anthorDetailNavigationBarView.moreBtn setImage:IChatUImage(@"AnthorDetail_more") forState:UIControlStateNormal];
        [_anthorDetailNavigationBarView.backBtn setImage:IChatUImage(@"AnthorDetail_back") forState:UIControlStateNormal];
    }
}

#pragma mark - func
- (void)clickedMoreBtn {
    [LXTAlertView alertActionWithTitle:nil message:nil actionArr:@[@"分享", @"举报", @"加入黑名单"] actionHandle:^(int index) {
        if (index == 0) {
            [self share];
        } if (index == 1) {
            [self report];
        } else if (index == 2) {
            [self blackUser];
        }
    }];
}

- (void)share {
    NSString *imageUrl = nil;
    if (_infoHandle.lunbotu.count > 0) {
        NSDictionary *dic = [_infoHandle.lunbotu firstObject];
        imageUrl = dic[@"t_img_url"];
    }
    
    id obj = nil;
    if (imageUrl.length > 0) {
        obj = imageUrl;
    } else {
        obj = [UIImage imageNamed:@"logo60"];
    }
    
    [[ShareManager shareInstance] shareWithTitle:[NSString stringWithFormat:@"您的好友[%@]邀请您——视频私聊",_infoHandle.t_nickName] content:@"请注意查收！" image:obj url:nil];
}

- (void)report {
    UIViewController *nowVC = [SLHelper getCurrentVC];
    YLReportController *reportVC = [YLReportController new];
    reportVC.title = @"举报";
    reportVC.godId = (int)self.anthorId;
    [nowVC.navigationController pushViewController:reportVC animated:YES];
}

- (void)blackUser {
    // 拉黑用户
    [YLNetworkInterface addBlackUserWithId:[NSString stringWithFormat:@"%ld", (long)self.anthorId] success:^{
        [SVProgressHUD showSuccessWithStatus:@"操作成功"];
    }];
}


@end

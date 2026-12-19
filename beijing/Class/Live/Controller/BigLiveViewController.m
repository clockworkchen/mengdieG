//
//  BigLiveViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/4/18.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLiveViewController.h"
#import "ToolManager.h"
#import "BigLivingViewController.h"
#import "BigLivingUserViewController.h"
#import "AnchorMatchingViewController.h"
#import "UserMatchingViewController.h"

#import "BigLiveCollectionViewCell.h"
#import "SpeedMatchingCollectionViewCell.h"

#import <MJRefresh.h>

static  NSString *const CollectionCell = @"BigLiveCollectionViewCell";

static  NSString *const SpeedCollectionCell = @"SpeedMatchingCollectionViewCell";


@interface BigLiveViewController () 
<
UICollectionViewDelegate,
UICollectionViewDataSource
>

@property (nonatomic, strong) UICollectionView      *collectionView;

@property (nonatomic, strong) NSMutableArray        *listArray;

@property (nonatomic, assign) NSInteger             listPage;

@end

@implementation BigLiveViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self setupUI];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
}

#pragma mark - UI
- (void)setupUI {
    self.navigationItem.title = @"直播";

    
    [self.view addSubview:self.collectionView];
    
    
    _collectionView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        self.listPage = 1;
        [self getDataWithList];
    }];
    
    _collectionView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingTarget:self refreshingAction:@selector(getDataWithList)];
    
    [_collectionView reloadData];
    
    [_collectionView.mj_header beginRefreshing];
    
    self.listArray = [NSMutableArray new];
    
    if ([YLUserDefault userDefault].t_role == 1) {
        //设置navigationBar rightBtn
        
        UIButton *liveBtn = [ToolManager defaultMutableColorButtonWithFrame:CGRectMake(0, 0, 150, 50) title:@"开启直播" isCycle:YES];
        [liveBtn addTarget:self action:@selector(clickedNaviRightBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:liveBtn];
        [liveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.view.mas_centerX);
            make.bottom.equalTo(self.view).offset(-SafeAreaBottomHeight-20);
            make.size.mas_equalTo(CGSizeMake(150, 50));
        }];
    }
}

- (void)getDataWithList {
    WEAKSELF
    [YLNetworkInterface getBigRoomList:[YLUserDefault userDefault].t_id page:_listPage block:^(NSMutableArray *listArray) {
        if (weakSelf.listPage == 1) {
            [weakSelf.collectionView.mj_header endRefreshing];
            [weakSelf.collectionView.mj_footer endRefreshing];
            [weakSelf.listArray removeAllObjects];
            if ([listArray count] < 10) {
                [weakSelf.collectionView.mj_footer endRefreshingWithNoMoreData];
            }
        } else {
            [weakSelf.collectionView.mj_footer endRefreshing];
            if ([listArray count] < 10) {
                [weakSelf.collectionView.mj_footer endRefreshingWithNoMoreData];
            }
        }
        [weakSelf.listArray addObjectsFromArray:listArray];
        [weakSelf.collectionView reloadData];
        weakSelf.listPage ++;
    }];
    
}

- (void)getDataWithAnchorMatchingRoom {
    [SVProgressHUD showWithStatus:@"努力加载中..."];
    [YLNetworkInterface getSpeedMatchRoom:[YLUserDefault userDefault].t_id block:^(int roomId) {
        if (roomId > 0) {
            AnchorMatchingViewController *matchVC = [[AnchorMatchingViewController alloc] init];
            matchVC.roomId = roomId;
            matchVC.modalPresentationStyle = UIModalPresentationFullScreen;
            [self presentViewController:matchVC animated:YES completion:nil];
        }
    }];
}


- (void)clickedNaviRightBtn {
    
    BigLivingViewController *vc = [[BigLivingViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:YES completion:nil];
}


#pragma mark - UICollectionViewDataSource
/** 每组cell的个数*/
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (!_listArray) {
        return 6;
    }
    return _listArray.count + 1;
}

/** cell的内容*/
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.section == 0 && indexPath.row == 0) {
        SpeedMatchingCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:SpeedCollectionCell forIndexPath:indexPath];
        if (!cell) {
            cell = [[SpeedMatchingCollectionViewCell alloc] init];
        }
        [cell startGCDTimer];
        cell.contentView.backgroundColor = [UIColor whiteColor];
        return cell;
    }
    
    BigLiveCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:CollectionCell forIndexPath:indexPath];
    if (!cell) {
        cell = [[BigLiveCollectionViewCell alloc] init];
    }
    
    if (_listArray.count > 0) {
        [cell initWithData:_listArray[indexPath.row-1]];
    }
    
    cell.contentView.backgroundColor = [UIColor whiteColor];
    return cell;
}

/** 总共多少组*/
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

/** 头部/底部*/
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    return nil;
}

#pragma mark - UICollectionViewDelegateFlowLayout
/** 每个cell的尺寸*/
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    return CGSizeMake((App_Frame_Width-15)/2, (App_Frame_Width-15)/2);
}

/** 头部的尺寸*/
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{

    return CGSizeMake(0,0);
    
}

/** 底部的尺寸*/
-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{
    
    return CGSizeMake(0, 0);
}


#pragma mark - UICollectionViewDelegate
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BigLivingListModel *handle = nil;

    if (indexPath.section == 0 && indexPath.row == 0) {
        //速配
        if ([YLUserDefault userDefault].t_role == 1) {
            //主播
            [self getDataWithAnchorMatchingRoom];
        } else {
            UserMatchingViewController *vc = [[UserMatchingViewController alloc] init];
            UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
            nav.modalPresentationStyle = UIModalPresentationFullScreen;
            [self presentViewController:nav animated:YES completion:nil];
        }
        return;
    }

    if (_listArray.count < indexPath.row) {
        return;
    }
    handle = _listArray[indexPath.row - 1];
    if (handle.t_user_id == [YLUserDefault userDefault].t_id) {
        //主播进自己的房间
        
        [self clickedNaviRightBtn];
    } else {
        
        BigLivingUserViewController *vc = [[BigLivingUserViewController alloc] init];
        vc.roomId = handle.t_room_id;
        vc.anthorId = handle.t_user_id;
        vc.chatRoomId = handle.t_chat_room_id;
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        [self presentViewController:nav animated:YES completion:nil];
    }
    
}

- (BOOL)collectionView:(UICollectionView *)collectionView shouldHighlightItemAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}


#pragma mark - Lazyload
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        [layout setScrollDirection:UICollectionViewScrollDirectionVertical];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 5;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(5, 0, App_Frame_Width-10,APP_Frame_Height-SafeAreaTopHeight-SafeAreaBottomHeight) collectionViewLayout:layout];
        _collectionView.backgroundColor = [UIColor whiteColor];
        _collectionView.delegate   = self;
        _collectionView.dataSource = self;
        _collectionView.showsVerticalScrollIndicator   = NO;
        _collectionView.showsHorizontalScrollIndicator = NO;
        if (@available(iOS 11.0, *)) {
            _collectionView.frame = CGRectMake(5, 0, App_Frame_Width-10,APP_Frame_Height-SafeAreaTopHeight-SafeAreaBottomHeight);
            _collectionView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }
        [_collectionView registerClass:[BigLiveCollectionViewCell class] forCellWithReuseIdentifier:CollectionCell];
        [_collectionView registerClass:[SpeedMatchingCollectionViewCell class] forCellWithReuseIdentifier:SpeedCollectionCell];
        
    }
    return _collectionView;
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

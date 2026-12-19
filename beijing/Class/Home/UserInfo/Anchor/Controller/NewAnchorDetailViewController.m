//
//  NewAnchorDetailViewController.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

// vc
#import "NewAnchorDetailViewController.h"
#import "AnthorDetailNavigationBarView.h"
#import "YLReportController.h"
#import "AnchorChatLivingViewController.h"
#import "BigLivingUserViewController.h"
#import "YLRechargeVipController.h"
#import "YLCloseListController.h"
#import "YLGiftCabinetController.h"
#import "AnchorPhotoViewController.h"
#import "VIPRechargeViewController.h"

// view
#import "NewAnchorDetailSectionHeaderView.h"
#import "NewAnchorDetailBottomView.h"
#import "NewDetailRZTableViewCell.h"
#import "NewDetailTDXCTableViewCell.h"
#import "NewDetailLXFSTableViewCell.h"
#import "NewDetailTDSPTableViewCell.h"
#import "NewDetailTDZLTableViewCell.h"
#import "NewDetailYWQMTableViewCell.h"
#import "NewDetailWDLWTableViewCell.h"
#import "NewDetailYHPJTableViewCell.h"
#import "NewDetailPJTableViewCell.h"
#import "GuardAlertView.h"
#import "CallAnchorGoldAlertView.h"

// model
#import "godnessInfoHandle.h"

// other
#import "LXTAlertView.h"
#import "ShareManager.h"
#import "ZYGiftRedEnvep.h"
#import "ChatLiveManager.h"
#import "VoiceManager.h"
#import "YLInsufficientManager.h"
#import "SDCycleScrollView.h"
#import "XLPhotoBrowser.h"

@interface NewAnchorDetailViewController ()<UITableViewDelegate, UITableViewDataSource>
{
    UITableView *detailTableView;
    NewAnchorDetailSectionHeaderView *sectionHeaderView;
    SDCycleScrollView *imageScrollView;
    UIView *cycleView;
    NSMutableArray *userCommetList;
    NSMutableArray *nearPersonList;
    NSMutableArray *giftList;
    NSMutableArray *photoArray;
    NSMutableArray *videoArray;
    NSString *guardGold;
    NSString *guardId;
}
@property (nonatomic, strong) AnthorDetailNavigationBarView *anthorDetailNavigationBarView;
@property (nonatomic, strong) godnessInfoHandle *infoHandle;

@end

@implementation NewAnchorDetailViewController

#pragma mark - VC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    userCommetList = [NSMutableArray array];
    nearPersonList = [NSMutableArray array];
    giftList = [NSMutableArray array];
    photoArray = [NSMutableArray array];
    videoArray = [NSMutableArray array];
    [self setUI];
    [self requestAnchorDetailData];
    [self requestGuardDetailIsShowAlert:NO];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
}

#pragma mark - net
- (void)requestAnchorDetailData {
    [self requestUserInfo];
    [self getAnchorPhoto];
    [self getAnchorVideo];
    [self getGiftList];
    [self getUserComment];
}

- (void)requestUserInfo {
    WEAKSELF;
    [YLNetworkInterface getGodnessUserData:[YLUserDefault userDefault].t_id coverUserId:(int)_anthorId block:^(godnessInfoHandle *handle) {
        weakSelf.infoHandle = handle;
        self->sectionHeaderView.infoHandle = handle;
        self.anthorDetailNavigationBarView.nickNameLb.text = handle.t_nickName;
        NSMutableArray *imageUrlArray = [NSMutableArray new];
        for (int i = 0; i < [handle.lunbotu count]; i++) {
            NSDictionary *dic = handle.lunbotu[i];
            [imageUrlArray addObject:dic[@"t_img_url"]];
        }
        if (imageUrlArray.count == 0) {
            [imageUrlArray addObject:[NSString stringWithFormat:@"%@", handle.t_handImg]];
        }
        self->imageScrollView.imageURLStringsGroup = imageUrlArray;
        
        NSIndexPath *indexPath0 = [NSIndexPath indexPathForRow:0 inSection:0];
        NSIndexPath *indexPath2 = [NSIndexPath indexPathForRow:2 inSection:0];
        NSIndexPath *indexPath4 = [NSIndexPath indexPathForRow:4 inSection:0];
        [self->detailTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath0,indexPath2, indexPath4, nil] withRowAnimation:UITableViewRowAnimationNone];
//        [self->detailTableView reloadData];
    }];
}

- (void)getAnchorPhoto {
    [YLNetworkInterface requestAnchorPhotoOrVideoWithAnchorId:(int)_anthorId type:0 page:1 success:^(NSArray *listArray) {
        NSIndexPath *indexPath1 = [NSIndexPath indexPathForRow:1 inSection:0];
        self->photoArray = [NSMutableArray arrayWithArray:listArray];
        [self->detailTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath1, nil] withRowAnimation:UITableViewRowAnimationNone];
    } fail:nil];
}

- (void)getAnchorVideo {
    [YLNetworkInterface requestAnchorPhotoOrVideoWithAnchorId:(int)_anthorId type:1 page:1 success:^(NSArray *listArray) {
        NSIndexPath *indexPath3 = [NSIndexPath indexPathForRow:3 inSection:0];
        self->videoArray = [NSMutableArray arrayWithArray:listArray];
        [self->detailTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath3, nil] withRowAnimation:UITableViewRowAnimationNone];
    } fail:nil];
}

- (void)getGiftList {
//    WEAKSELF
    [YLNetworkInterface getIntimateAndGift:(int)_anthorId block:^(NSArray *intimates, NSArray *gifts) {
        self->nearPersonList = [NSMutableArray arrayWithArray:intimates];
        self->giftList = [NSMutableArray arrayWithArray:gifts];
        NSIndexPath *indexPath5 = [NSIndexPath indexPathForRow:5 inSection:0];
        NSIndexPath *indexPath6 = [NSIndexPath indexPathForRow:6 inSection:0];
        [self->detailTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath5, indexPath6, nil] withRowAnimation:UITableViewRowAnimationNone];
    }];
}

- (void)getUserComment {
    [YLNetworkInterface getEvaluationList:(int)_anthorId block:^(NSMutableArray *listArray) {
        if ([listArray count] > 0) {
            self->userCommetList = [NSMutableArray arrayWithArray:listArray];
            [self->detailTableView reloadData];
        }
    }];
}

- (void)requestGuardDetailIsShowAlert:(BOOL)isShowAlert {
    [YLNetworkInterface getGuardSuccess:^(NSString *giftGold, NSString *giftId) {
        self->guardGold = giftGold;
        self->guardId = giftId;
        if (isShowAlert == YES) {
            [self showGuardAlert];
        }
    }];
}

#pragma mark - UI
- (void)setUI {
    [self setTable];
    [self setNav];
    [self setBottomView];
}

- (void)setTable {
    detailTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height-SafeAreaBottomHeight+49-80) style:UITableViewStyleGrouped];
    detailTableView.delegate = self;
    detailTableView.dataSource = self;
    detailTableView.tableFooterView = [UIView new];
    detailTableView.showsVerticalScrollIndicator = NO;
    detailTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    detailTableView.bounces = NO;
    [detailTableView registerClass:[NewDetailRZTableViewCell class] forCellReuseIdentifier:@"rzCell"];
    [detailTableView registerClass:[NewDetailTDXCTableViewCell class] forCellReuseIdentifier:@"tdxcCell"];
    [detailTableView registerClass:[NewDetailLXFSTableViewCell class] forCellReuseIdentifier:@"lxfsCell"];
    [detailTableView registerClass:[NewDetailTDSPTableViewCell class] forCellReuseIdentifier:@"tdspCell"];
    [detailTableView registerClass:[NewDetailTDZLTableViewCell class] forCellReuseIdentifier:@"tdzlCell"];
    [detailTableView registerClass:[NewDetailYWQMTableViewCell class] forCellReuseIdentifier:@"ywqmCell"];
    [detailTableView registerClass:[NewDetailWDLWTableViewCell class] forCellReuseIdentifier:@"wdlwCell"];
    [detailTableView registerClass:[NewDetailYHPJTableViewCell class] forCellReuseIdentifier:@"yhpjCell"];
    [detailTableView registerClass:[NewDetailPJTableViewCell class] forCellReuseIdentifier:@"pjCell"];
    [self.view addSubview:detailTableView];
    if (@available(iOS 11.0, *)) {
        detailTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        if (@available(iOS 13.0, *)) {
            detailTableView.automaticallyAdjustsScrollIndicatorInsets = NO;
        } else {
            // Fallback on earlier versions
        }
    }
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, App_Frame_Width*0.95)];
    view.backgroundColor = UIColor.clearColor;
    detailTableView.tableHeaderView = view;
    
    imageScrollView = [[SDCycleScrollView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, App_Frame_Width*0.95)];
    imageScrollView.backgroundColor = XZRGB(0xebebeb);
    imageScrollView.bannerImageViewContentMode = UIViewContentModeScaleAspectFill;
    imageScrollView.placeholderImage = [UIImage imageNamed:@"loading"];
    imageScrollView.pageControlBottomOffset = 15;
    imageScrollView.currentPageDotColor = XZRGB(0xae4ffd);
    imageScrollView.pageDotColor = UIColor.whiteColor;
    [view addSubview:imageScrollView];
    WEAKSELF;
    imageScrollView.clickItemOperationBlock = ^(NSInteger currentIndex) {
        // 封面图点击block
        [weakSelf clickedBannerImage:currentIndex];
    };
    
    cycleView = [[UIView alloc] initWithFrame:CGRectMake(0, view.height-20, view.width, 21)];
    cycleView.backgroundColor = UIColor.whiteColor;
    [view addSubview:cycleView];
    
    UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:cycleView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(20, 20)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = cycleView.bounds;
    maskLayer.path = maskPath.CGPath;
    cycleView.layer.mask = maskLayer;
}

- (void)setNav {
    _anthorDetailNavigationBarView = [[AnthorDetailNavigationBarView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, SafeAreaTopHeight)];
    _anthorDetailNavigationBarView.nickNameLb.text = @"个人资料";
    [_anthorDetailNavigationBarView.backBtn addTarget:self action:@selector(backButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [_anthorDetailNavigationBarView.moreBtn addTarget:self action:@selector(clickedMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_anthorDetailNavigationBarView];
}

- (void)setBottomView {
    WEAKSELF;
    CGFloat height = SafeAreaBottomHeight-49+80;
    NewAnchorDetailBottomView *bottomView = [[NewAnchorDetailBottomView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-height, App_Frame_Width, height)];
    bottomView.bottomViewButtonClick = ^(NSInteger index) {
        if (index == 0) {
            //打招呼
            [weakSelf callButtonClick];
        } else if (index == 1) {
            //私信
            [weakSelf chat];
        } else if (index == 2) {
            // 礼物
            [weakSelf sendGift];
        } else if (index == 3) {
            // 守护
            [weakSelf guardAnchor];
        } else if (index == 4) {
            //视频
            [weakSelf videoChat];
        } else if (index == 5) {
            //语音
            [weakSelf voiceChat];
        }
    };
    [self.view addSubview:bottomView];
}

#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 8+userCommetList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        NewDetailRZTableViewCell *rzCell = [tableView dequeueReusableCellWithIdentifier:@"rzCell"];
        rzCell.infoHandle = _infoHandle;
        return rzCell;
    } else if (indexPath.row == 1) {
        NewDetailTDXCTableViewCell *tdxcCell = [tableView dequeueReusableCellWithIdentifier:@"tdxcCell"];
        tdxcCell.photoArray = photoArray;
        return tdxcCell;
    } else if (indexPath.row == 2) {
        WEAKSELF;
        NewDetailLXFSTableViewCell *lxfsCell = [tableView dequeueReusableCellWithIdentifier:@"lxfsCell"];
        lxfsCell.infoHandle = _infoHandle;
        lxfsCell.contectButtonClick = ^(NSInteger index) {
            [weakSelf contectButtonClick:index];
        };
        return lxfsCell;
    } else if (indexPath.row == 3) {
        NewDetailTDSPTableViewCell *tdspCell = [tableView dequeueReusableCellWithIdentifier:@"tdspCell"];
        tdspCell.videoArray = videoArray;
        return tdspCell;
    } else if (indexPath.row == 4) {
        NewDetailTDZLTableViewCell *tdzlCell = [tableView dequeueReusableCellWithIdentifier:@"tdzlCell"];
        tdzlCell.infoHandle = _infoHandle;
        return tdzlCell;
    } else if (indexPath.row == 5) {
        NewDetailYWQMTableViewCell *ywqmCell = [tableView dequeueReusableCellWithIdentifier:@"ywqmCell"];
        ywqmCell.nearArray = nearPersonList;
        return ywqmCell;
    } else if (indexPath.row == 6) {
        NewDetailWDLWTableViewCell *wdlwCell = [tableView dequeueReusableCellWithIdentifier:@"wdlwCell"];
        if (_infoHandle.t_role == 1) {
            wdlwCell.cellTitle = @"TA的礼物";
        } else {
            wdlwCell.cellTitle = @"送出礼物";
        }
        wdlwCell.giftArray = giftList;
        return wdlwCell;
    } else if (indexPath.row == 7) {
        NewDetailYHPJTableViewCell *yhpjCell = [tableView dequeueReusableCellWithIdentifier:@"yhpjCell"];
        if (_infoHandle.t_role == 1) {
            yhpjCell.cellTitle = @"用户评价";
        } else {
            yhpjCell.cellTitle = @"主播评价";
        }
        return yhpjCell;
    }
    NewDetailPJTableViewCell *pjCell = [tableView dequeueReusableCellWithIdentifier:@"pjCell"];
    if (userCommetList.count > indexPath.row-8) {
        pjCell.commentHandle = userCommetList[indexPath.row-8];
    }
    return pjCell;
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        return 100;
    } else if (indexPath.row == 1 || indexPath.row == 4) {
        return 140;
    } else if (indexPath.row == 2) {
        if (_infoHandle.t_role == 1) {
            return 90;
        } else {
            return 0;
        }
    } else if (indexPath.row == 5 || indexPath.row == 6) {
        return 90;
    } else if (indexPath.row == 3) {
        return 190;
    } else if (indexPath.row == 7) {
        return 40;
    } else {
        return 50;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 90;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    sectionHeaderView = [[NewAnchorDetailSectionHeaderView alloc] init];
    sectionHeaderView.infoHandle = _infoHandle;
    WEAKSELF;
    sectionHeaderView.followButtonClickBlock = ^(bool isFollow) {
        weakSelf.infoHandle.isFollow = isFollow;
    };
    sectionHeaderView.guardButtonClick = ^{
        [weakSelf guardAnchor];
    };
    return sectionHeaderView;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.001;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 0.001)];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 1) {
        UIViewController *nowVC = [SLHelper getCurrentVC];
        //相册
        AnchorPhotoViewController *photoVC = [[AnchorPhotoViewController alloc] init];
        photoVC.anchorId = self.anthorId;
        photoVC.type = 0;
        [nowVC.navigationController pushViewController:photoVC animated:YES];
    } else if (indexPath.row == 3) {
        //视频
        UIViewController *nowVC = [SLHelper getCurrentVC];
        AnchorPhotoViewController *photoVC = [[AnchorPhotoViewController alloc] init];
        photoVC.anchorId = self.anthorId;
        photoVC.type = 1;
        [nowVC.navigationController pushViewController:photoVC animated:YES];
    } else if (indexPath.row == 5) {
        //亲密
        UIViewController *nowVC = [SLHelper getCurrentVC];
        YLCloseListController *closeListVC  = [YLCloseListController new];
        closeListVC.title = @"亲密榜";
        closeListVC.godId = (int)_anthorId;
        [nowVC.navigationController pushViewController:closeListVC animated:YES];
    } else if (indexPath.row == 6) {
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
    CGFloat offsetY = scrollView.contentOffset.y;
    
//    if (offsetY < SafeAreaTopHeight) {
//        detailTableView.contentInset = UIEdgeInsetsMake(offsetY, 0, 0, 0);
////        detailTableView.height = APP_Frame_Height-SafeAreaBottomHeight+49-80-offsetY;
//    } else if (offsetY > SafeAreaTopHeight){
//        detailTableView.contentInset = UIEdgeInsetsMake(SafeAreaTopHeight, 0, 0, 0);
////        detailTableView.height = APP_Frame_Height-SafeAreaBottomHeight+49-80-SafeAreaTopHeight;
//    } else {
//        detailTableView.contentInset = UIEdgeInsetsZero;
////        detailTableView.height = APP_Frame_Height-SafeAreaBottomHeight+49-80;
//    }
    
    if (offsetY > 0) {
        CGFloat alpha = offsetY/(App_Frame_Width*0.9-SafeAreaTopHeight);

        _anthorDetailNavigationBarView.bgView.alpha = alpha;
        [_anthorDetailNavigationBarView.moreBtn setImage:IChatUImage(@"AnthorDetail_more_black") forState:UIControlStateNormal];
        [_anthorDetailNavigationBarView.backBtn setImage:IChatUImage(@"AnthorDetail_back_black") forState:UIControlStateNormal];
        
//        CGFloat cycle = 20 - offsetY/(App_Frame_Width*0.9-SafeAreaTopHeight)*20;
//        if (cycle < 0) {
//            cycle = 0;
//        }if (cycle > 20) {
//            cycle = 20;
//        }
//        @autoreleasepool {
//            UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:sectionHeaderView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(cycle, cycle)];
//            CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
//            maskLayer.frame = sectionHeaderView.bounds;
//            maskLayer.path = maskPath.CGPath;
//            cycleView.layer.mask = maskLayer;
//        }
    } else {
        _anthorDetailNavigationBarView.bgView.alpha = 0;
        [_anthorDetailNavigationBarView.moreBtn setImage:IChatUImage(@"AnthorDetail_more") forState:UIControlStateNormal];
        [_anthorDetailNavigationBarView.backBtn setImage:IChatUImage(@"AnthorDetail_back") forState:UIControlStateNormal];
        
//        @autoreleasepool {
//            UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:sectionHeaderView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(20, 20)];
//            CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
//            maskLayer.frame = sectionHeaderView.bounds;
//            maskLayer.path = maskPath.CGPath;
//            cycleView.layer.mask = maskLayer;
//        }
    }
}

#pragma mark - func
- (void)backButtonClick {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)clickedBannerImage:(NSInteger)index {
    [XLPhotoBrowser showPhotoBrowserWithImages:imageScrollView.imageURLStringsGroup currentImageIndex:index];
}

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

#pragma mark - guard
- (void)guardAnchor {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
//    if ([YLUserDefault userDefault].t_is_vip != 0 && [YLUserDefault userDefault].t_is_svip != 0) {
//        [LXTAlertView vipWithContet:@"VIP用户才可守护"];
//        return;
//    }
    if (guardId == nil || guardGold == nil) {
        [self requestGuardDetailIsShowAlert:YES];
        return;
    }
    [self showGuardAlert];
}

- (void)showGuardAlert {
    WEAKSELF;
    GuardAlertView *alertV = [[GuardAlertView alloc] init];
    alertV.sureButtonClick = ^{
        [weakSelf sendGuardGift];
    };
    [alertV showWithGold:guardGold];
}

- (void)sendGuardGift {
    [SVProgressHUD show];
    [YLNetworkInterface userGiveGiftCoverConsumeUserIds:[NSString stringWithFormat:@"%ld", (long)_anthorId] giftId:[guardId intValue] giftNum:1 block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"守护成功"];
        }else{
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        }
    }];
}


#pragma mark - contect button click
- (void)contectButtonClick:(NSInteger)index {
    if ([YLUserDefault userDefault].t_is_svip != 0) {
        [LXTAlertView svipWithContet:@"SVIP用户才可查看联系方式"];
        return;
    }
    NSString *msg = nil;
    NSDictionary *dic  = [_infoHandle.anchorSetup firstObject];
    if (index == 0) {
        //微信
        if (_infoHandle.isWeixin == 1 || _infoHandle.t_idcard == [YLUserDefault userDefault].t_id+10000) {
            [self showLookUserInfoAlertWithData:_infoHandle.t_weixin name:@"微信号"];
            return;
        }
        msg = [NSString stringWithFormat:@"本次查看将消费您%@金币",dic[@"t_weixin_gold"]];
        
    } else if (index == 1) {
        // QQ
        if (_infoHandle.isQQ == 1 || _infoHandle.t_idcard == [YLUserDefault userDefault].t_id+10000) {
            [self showLookUserInfoAlertWithData:_infoHandle.t_qq name:@"QQ号"];
            return;
        }
        msg = [NSString stringWithFormat:@"本次查看将消费您%@金币",dic[@"t_qq_gold"]];
    } else {
        //手机
        if (_infoHandle.isPhone == 1 || _infoHandle.t_idcard == [YLUserDefault userDefault].t_id+10000) {
            [self showLookUserInfoAlertWithData:_infoHandle.t_phone name:@"手机号"];
            return;
        }
        msg = [NSString stringWithFormat:@"本次查看将消费您%@金币",dic[@"t_phone_gold"]];
    }
    [self showAlertView:msg index:index];
}

- (void)showLookUserInfoAlertWithData:(NSString *)string name:(NSString *)name{
    [LXTAlertView alertViewWithTitle:@"" message:[NSString stringWithFormat:@"%@:%@", name, string] cancleTitle:@"取消" sureTitle:@"复制" sureHandle:^{
        
        UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
        pasteboard.string = string;
        [SVProgressHUD showSuccessWithStatus:[NSString stringWithFormat:@"%@复制成功", name]];
    }];
}

- (void)showAlertView:(NSString *)msg index:(NSInteger)index {
    [LXTAlertView alertViewDefaultWithTitle:@"温馨提示" message:msg sureHandle:^{
        if (index == 0) {
            [self seeWeixin];
        } else if (index == 1) {
            [self seeQQ];
        } else if (index == 2) {
            [self seePhone];
        }
    }];
}

- (void)seeWeixin {
    [YLNetworkInterface seeWeiXinConsumeUserId:[YLUserDefault userDefault].t_id
                           coverConsumeUserId:(int)self.anthorId
                                        block:^(NSDictionary *dic)
    {
        NSInteger code = [dic[@"m_istatus"]intValue];
        if (code == 1) {
            self.infoHandle.isWeixin = 1;
            self.infoHandle.t_weixin = dic[@"m_object"];
            [self showLookUserInfoAlertWithData:self.infoHandle.t_weixin name:@"微信号"];
        } else if (code == -1) {
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        }
    }];
}

- (void)seeQQ {
    [YLNetworkInterface seeQQConsumeUserId:[YLUserDefault userDefault].t_id
                           coverConsumeUserId:(int)self.anthorId
                                        block:^(NSDictionary *dic)
    {
        NSInteger code = [dic[@"m_istatus"]intValue];
        if (code == 1) {
            self.infoHandle.isQQ = 1;
            self.infoHandle.t_qq = dic[@"m_object"];
            [self showLookUserInfoAlertWithData:self.infoHandle.t_qq name:@"QQ号"];
        } else if (code == -1) {
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        }
    }];
}

- (void)seePhone {
    [YLNetworkInterface seePhoneConsumeUserId:[YLUserDefault userDefault].t_id coverConsumeUserId:(int)self.anthorId block:^(NSDictionary *dic) {
        NSInteger code = [dic[@"m_istatus"]intValue];
        if (code == 1) {
            self.infoHandle.isPhone = 1;
            self.infoHandle.t_phone = dic[@"m_object"];
            [self showLookUserInfoAlertWithData:self.infoHandle.t_phone name:@"手机号"];
        } else if (code == -1){
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        }
    }];
}


#pragma mark - bottom button click
- (void)callButtonClick {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    if (_infoHandle.isGreet == YES) {
        [SVProgressHUD showInfoWithStatus:@"每天只能打一次招呼"];
        return;
    }
    [SVProgressHUD show];
    [YLNetworkInterface greetToAnchorWithAnchorId:(int)_anthorId success:^{
        [self sendMessage];
    }];
}

- (void)sendMessage {
    TIMConversation *c2cConversation = [[TIMManager sharedInstance] getConversation:TIM_C2C receiver:[NSString stringWithFormat:@"%d", _infoHandle.t_idcard]];
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:@"你好，看了你的资料，我很喜欢，方便聊碰碰吗？"];
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:textElem];
    [c2cConversation sendMessage:msg succ:^(){
        self.infoHandle.isGreet = YES;
        [SVProgressHUD showSuccessWithStatus:@"打招呼成功"];
    }fail:^(int code, NSString * err) {
        [SVProgressHUD dismiss];
        [LXTAlertView alertViewDefaultOnlySureWithTitle:@"失败" message:[NSString stringWithFormat:@"出错了->code:%d,msg:%@",code,err]];
    }];
}

- (void)chat {
    [YLPushManager pushChatViewController:_anthorId otherSex:_infoHandle.t_sex];
}

- (void)sendGift {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
    } else {
        [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_anthorId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
            if (isSuccess) {
                [SVProgressHUD showInfoWithStatus:@"礼物赠送成功"];
            }
        }];
    }
}

- (void)videoChat {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    if (_infoHandle.bigRoomData) {
        if ([_infoHandle.bigRoomData[@"t_is_debut"] integerValue] == 1) {
            [self clickedLivingBtn];
            return;
        }
    }
    if (_infoHandle.t_role == 1) {
        NSString *t_video_gold;
           if ([_infoHandle.anchorSetup count] > 0) {
               NSDictionary *dic  = [_infoHandle.anchorSetup firstObject];
               t_video_gold = [NSString stringWithFormat:@"%@",dic[@"t_video_gold"]];
               if (t_video_gold == 0) {
                   [self videoAnchor];
                   return;
               }
           } else {
               [SVProgressHUD showInfoWithStatus:@"收费查询异常"];
               return;
           }
           WEAKSELF;
           CallAnchorGoldAlertView *alertView = [[CallAnchorGoldAlertView alloc] initWithType:1 price:t_video_gold];
           alertView.sureButtonClick = ^{
               [weakSelf videoAnchor];
           };
    } else {
        [self videoAnchor];
    }
}

- (void)videoAnchor {
    [[ChatLiveManager shareInstance] getVideoChatAutographWithOtherId:(int)_anthorId type:1 fail:nil];
}

- (void)voiceChat {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    
    if (_infoHandle.t_role == 1) {
        NSString *t_voice_gold;
        if ([_infoHandle.anchorSetup count] > 0) {
            NSDictionary *dic  = [_infoHandle.anchorSetup firstObject];
            t_voice_gold = [NSString stringWithFormat:@"%@", dic[@"t_voice_gold"]];
            if (t_voice_gold == 0) {
                [self voiceAnchor];
                return;
            }
        } else {
            [SVProgressHUD showInfoWithStatus:@"收费查询异常"];
            return;
        }
        WEAKSELF;
        CallAnchorGoldAlertView *alertView = [[CallAnchorGoldAlertView alloc] initWithType:0 price:t_voice_gold];
        alertView.sureButtonClick = ^{
            [weakSelf voiceAnchor];
        };
    } else {
        [self voiceAnchor];
    }
}

- (void)voiceAnchor {
    [[VoiceManager shareManager] callOtherWithOtherId:_anthorId isJiedan:NO chatType:2];
}

- (void)clickedLivingBtn {
    UIViewController *nowVC = [SLHelper getCurrentVC];
    BigLivingUserViewController *vc = [[BigLivingUserViewController alloc] init];
    NSDictionary *bigRoomData = _infoHandle.bigRoomData;
    vc.roomId = [bigRoomData[@"t_room_id"] integerValue];
    vc.anthorId = _anthorId;
    vc.chatRoomId = [bigRoomData[@"t_chat_room_id"] integerValue];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [nowVC presentViewController:nav animated:YES completion:nil];
}

@end

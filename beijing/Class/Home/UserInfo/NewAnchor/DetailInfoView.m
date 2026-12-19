//
//  DetailInfoView.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/4.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "DetailInfoView.h"
#import "NewDetailTDZLTableViewCell.h"
#import "NewDetailYHPJTableViewCell.h"
#import "NewDetailPJTableViewCell.h"
#import "NewDetailRZTableViewCell.h"
#import "NewDetailLXFSTableViewCell.h"
#import "YLInsufficientManager.h"

@interface DetailInfoView()
{
    UIViewController *curVC;
}
@property (nonatomic, copy) void(^scrollCallback)(UIScrollView *scrollView);
@end

@implementation DetailInfoView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setSubViewsWithFrame:frame];
        curVC = [SLHelper getCurrentVC];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.tableView.frame = self.bounds;
}

#pragma mark - subViews
- (void)setSubViewsWithFrame:(CGRect)frame {
    _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, frame.size.width, frame.size.height) style:UITableViewStylePlain];
    self.tableView.backgroundColor = [UIColor whiteColor];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.showsVerticalScrollIndicator = NO;
    self.tableView.scrollsToTop = NO;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 20)];
    [self.tableView registerClass:[NewDetailRZTableViewCell class] forCellReuseIdentifier:@"rzCell"];
    [self.tableView registerClass:[NewDetailLXFSTableViewCell class] forCellReuseIdentifier:@"lxfsCell"];
    [self.tableView registerClass:[NewDetailTDZLTableViewCell class] forCellReuseIdentifier:@"tdzlCell"];
    [self.tableView registerClass:[NewDetailYHPJTableViewCell class] forCellReuseIdentifier:@"yhpjCell"];
    [self.tableView registerClass:[NewDetailPJTableViewCell class] forCellReuseIdentifier:@"pjCell"];
    [self addSubview:self.tableView];
}

#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 4+_userCommetList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        NewDetailRZTableViewCell *rzCell = [tableView dequeueReusableCellWithIdentifier:@"rzCell"];
        rzCell.infoHandle = _infoHandle;
        return rzCell;
    } else if (indexPath.row == 1) {
        WEAKSELF;
        NewDetailLXFSTableViewCell *lxfsCell = [tableView dequeueReusableCellWithIdentifier:@"lxfsCell"];
        lxfsCell.infoHandle = _infoHandle;
        lxfsCell.contectButtonClick = ^(NSInteger index) {
            [weakSelf contectButtonClick:index];
        };
        return lxfsCell;
    } else if (indexPath.row == 2) {
        NewDetailTDZLTableViewCell *tdzlCell = [tableView dequeueReusableCellWithIdentifier:@"tdzlCell"];
        tdzlCell.infoHandle = _infoHandle;
        return tdzlCell;
    } else if (indexPath.row == 3) {
        NewDetailYHPJTableViewCell *yhpjCell = [tableView dequeueReusableCellWithIdentifier:@"yhpjCell"];
        if (_infoHandle.t_role == 1) {
            yhpjCell.cellTitle = @"用户评价";
        } else {
            yhpjCell.cellTitle = @"主播评价";
        }
        return yhpjCell;
    }
    NewDetailPJTableViewCell *pjCell = [tableView dequeueReusableCellWithIdentifier:@"pjCell"];
    if (_userCommetList.count > indexPath.row-4) {
        pjCell.commentHandle = _userCommetList[indexPath.row-4];
    }
    return pjCell;
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        return 100;
    } else if (indexPath.row == 1) {
        if (_infoHandle.t_role == 1) {
            return 90;
        } else {
            return 0;
        }
    } else if (indexPath.row == 2) {
        return 160;
    } else if (indexPath.row == 3) {
        return 40;
    } else {
        return 50;
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    !self.scrollCallback?:self.scrollCallback(scrollView);
}

#pragma mark - JXPagingViewListViewDelegate
- (UIScrollView *)listScrollView {
    return self.tableView;
}

- (void)listViewDidScrollCallback:(void (^)(UIScrollView *))callback {
    self.scrollCallback = callback;
}

- (void)listViewLoadDataIfNeeded {
    [self.tableView reloadData];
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

@end

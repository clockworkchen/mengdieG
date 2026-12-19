//
//  YLCloseListController.m
//  beijing
//
//  Created by zhou last on 2018/10/26.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLCloseListController.h"
#import "closeListCell.h"
#import <Masonry.h>
#import "NSString+Extension.h"
#import "DefineConstants.h"
#import "YLNetworkInterface.h"
#import <MJRefresh.h>
#import "newIntimateHandle.h"
#import <SVProgressHUD.h>
#import <UIImageView+WebCache.h>
#import "NSString+Util.h"

#define nameWidth App_Frame_Width - 129 -15 - 28
@interface YLCloseListController ()
{
    int page; //页码
    NSMutableArray *clostListArray;//亲密榜数组
}

@property (weak, nonatomic) IBOutlet UITableView *clistTableView;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *bottomConstraint;


@end

@implementation YLCloseListController

- (void)viewWillAppear:(BOOL)animated
{
    [self.navigationController setNavigationBarHidden:NO];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    _bottomConstraint.constant = SafeAreaBottomHeight-49;
    
    self.clistTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        // 进入刷新状态后会自动调用这个block
        self->page = 1;
        [self getIntimateData:self->page];
    }];
    [self.clistTableView.mj_header beginRefreshing];
    self.clistTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingTarget:self refreshingAction:@selector(loadIntimateData)];
}


#pragma mark ---- 获取亲密榜数据
- (void)getIntimateData:(int)page
{
    dispatch_queue_t queue = dispatch_queue_create("获取亲密榜数据", DISPATCH_QUEUE_CONCURRENT);
    //使用异步函数封装三个任务
    dispatch_async(queue, ^{
        [YLNetworkInterface getAnthorIntimateList:self.godId page:page block:^(NSMutableArray *listArray) {
            if (self->page== 1) {
                self->clostListArray = [NSMutableArray array];
                self->clostListArray = listArray;
            }else{
                for (newIntimateHandle *handle in listArray) {
                    [self->clostListArray addObject:handle];
                }
            }
            
            if (self->clostListArray.count == 0) {
                [SVProgressHUD showInfoWithStatus:@"没有数据"];
            }
            
            [self.clistTableView reloadData];
            [self.clistTableView.mj_footer endRefreshing];
            [self.clistTableView.mj_header endRefreshing];
        }];
    });
}

#pragma mark ---- 加载更多数据
- (void)loadIntimateData
{
    if (clostListArray.count != 0) {
        newIntimateHandle *handle = clostListArray[0];
        if (handle.pageCount > page) {
            page ++;
            
            [self getIntimateData:self->page];
        }else{
            if (self.clistTableView.mj_footer.isRefreshing) {
                [self.clistTableView.mj_footer endRefreshing];
                [self.clistTableView.mj_footer endRefreshingWithNoMoreData];
            }
        }
    }else{
        if (self.clistTableView.mj_footer.isRefreshing) {
            [self.clistTableView.mj_footer endRefreshing];
            [self.clistTableView.mj_footer endRefreshingWithNoMoreData];
        }
    }
}

#pragma mark mark ---- tableView
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return clostListArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 75;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section;
{
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    closeListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"closeListCell"];
    if (!cell) {
        cell = [[[NSBundle mainBundle] loadNibNamed:@"closeListCell" owner:nil options:nil] firstObject];
    }else{
        //删除cell的所有子视图
        while ([cell.contentView.subviews lastObject] != nil)
        {
            [(UIView*)[cell.contentView.subviews lastObject] removeFromSuperview];
        }
    }
    
    if (clostListArray.count != 0) {
        newIntimateHandle *handle = clostListArray[indexPath.row];
        //昵称
        cell.nickNameLabel.text = handle.t_nickName;
        
        float  width =  [cell.nickNameLabel.text sizeWithMaxWidth:nameWidth andFont:PingFangSCFont(15)].width+10;
        if (width > nameWidth) {
            width = nameWidth;
        }
        cell.nameWidthConstraint.constant = width;
        //lv
        UIImage *coinImg = [UIImage imageNamed:[NSString stringWithFormat:@"godness_top%d",handle.grade]];
        cell.lvImgView.image = coinImg;
        
        //头像
        if (![NSString isNullOrEmpty:handle.t_handImg]) {
            [cell.headImgView sd_setImageWithURL:[NSURL URLWithString:handle.t_handImg] placeholderImage:[UIImage imageNamed:@"default"]];
        }else{
            cell.headImgView.image = [UIImage imageNamed:@"default"];
        }
        [cell.headImgView.layer setCornerRadius:20.];
        [cell.headImgView setClipsToBounds:YES];
        [cell.headImgView setContentMode:UIViewContentModeScaleToFill];
        
        //亲密度
        cell.intimacyLabel.text = [NSString stringWithFormat:@"亲密度:%d",handle.totalGold];
        
        //对主播每消费1金币增加1点亲密度
        
        if (indexPath.row == 0) {
            cell.rankImgView.image = [UIImage imageNamed:@"closelist_first"];
            cell.rankNumLabel.hidden = YES;
            cell.rankImgView.hidden = NO;
        }else if (indexPath.row == 1){
            cell.rankImgView.image = [UIImage imageNamed:@"closelist_second"];
            cell.rankNumLabel.hidden = YES;
            cell.rankImgView.hidden = NO;
        }else if (indexPath.row == 2){
            cell.rankImgView.image = [UIImage imageNamed:@"closelist_third"];
            cell.rankNumLabel.hidden = YES;
            cell.rankImgView.hidden = NO;
        }else{
            cell.rankNumLabel.hidden = NO;
            cell.rankImgView.hidden = YES;
            cell.rankNumLabel.text = [NSString stringWithFormat:@"%ld",indexPath.row + 1];
        }
    }
    
    return cell;
}


- (nullable UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section;   // custom view for footer. will be adjusted to default or specified footer height
{
//    UILabel *titleLabel = [[UILabel alloc] init];
//    titleLabel.frame = CGRectMake(App_Frame_Width/2. - 120, 15, 240, 15);
//    titleLabel.textColor = IColor(231, 231, 231);
//    titleLabel.textAlignment = NSTextAlignmentCenter;
//    titleLabel.font = PingFangSCFont(12);
//    titleLabel.text = @"对主播每消费1金币增加1点亲密度";
//    return titleLabel;
    return nil;
}



@end

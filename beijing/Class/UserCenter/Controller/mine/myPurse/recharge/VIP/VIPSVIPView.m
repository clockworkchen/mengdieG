//
//  VIPSVIPView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/25.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "VIPSVIPView.h"
#import "VIPPriceView.h"

@implementation VIPSVIPView
{
    int vipType;
    UILabel *topTitleL;
    UIScrollView *vipScr;
    UIView *payListView;
    UIButton *rechargeBtn;
    int payId;
}

#pragma mark - init
- (instancetype)initWithFrame:(CGRect)frame Type:(int)type {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        vipType = type;
        payId = 0;
        [self setSubViews];
    }
    return self;
}

#pragma mark - set data
- (void)setPayListViewData:(NSArray *)array {
    _payList = array;
    payListView.height = 60*((array.count+2)/3);
    rechargeBtn.y = CGRectGetMaxY(payListView.frame)+30;
    vipScr.contentSize = CGSizeMake(App_Frame_Width, CGRectGetMaxY(rechargeBtn.frame)+50);
    
    CGFloat width = (App_Frame_Width-16)/3;
    for (int i = 0; i < array.count; i ++) {
        vipSetMealHandle *handle = array[i];
        VIPPriceView *priceView = [[VIPPriceView alloc] initWithFrame:CGRectMake(8+(i%3)*width, 60*(i/3), width, 60) handle:handle];
        [payListView addSubview:priceView];
        if (i == 0) {
            priceView.selected = YES;
            payId = handle.t_id;
            [rechargeBtn setTitle:[NSString stringWithFormat:@"立即支付%@元", handle.t_money] forState:0];
        }
        priceView.mainBtn.tag = 100+i;
        priceView.tag = 1000+i;
        [priceView.mainBtn addTarget:self action:@selector(priceViewClick:) forControlEvents:UIControlEventTouchUpInside];
    }
}

- (void)setEndTime:(NSString *)endTime {
    if (endTime.length > 0 && ![endTime containsString:@"null"]) {
        topTitleL.text = [NSString stringWithFormat:@"%@到期", endTime];
    } else {
        topTitleL.text = @"未开通";
    }
}

#pragma mark - func
- (void)rechargeButtonClick:(UIButton *)sender {
    if (self.payButtonClick) {
        self.payButtonClick(payId);
    }
}

- (void)priceViewClick:(UIButton *)sender {
    NSInteger index = sender.tag - 100;
    for (int i = 0; i < _payList.count; i ++) {
        VIPPriceView *priceView = [vipScr viewWithTag:i+1000];
        priceView.selected = NO;
    }
    VIPPriceView *priceView = [vipScr viewWithTag:index+1000];
    priceView.selected = YES;
    
    if (_payList.count > index) {
        vipSetMealHandle *handle = _payList[index];
        payId = handle.t_id;
        [rechargeBtn setTitle:[NSString stringWithFormat:@"立即支付%@元", handle.t_money] forState:0];
    } else {
        [SVProgressHUD showInfoWithStatus:@"未知错误"];
    }
}

#pragma mark - subViews
- (void)setSubViews {
    UIImageView *topBGImageView = [[UIImageView alloc] initWithFrame:CGRectMake(17, 0, self.width-34, 73)];
    topBGImageView.image = [UIImage imageNamed:[self topBGImageName]];
    [self addSubview:topBGImageView];
    
    UIImageView *topTitleImageV = [[UIImageView alloc] initWithFrame:CGRectMake(10, 23, 90, 27)];
    topTitleImageV.image = [UIImage imageNamed:[self topTitleImageName]];
    topTitleImageV.contentMode = UIViewContentModeCenter;
    [topBGImageView addSubview:topTitleImageV];
    
    topTitleL = [UIManager initWithLabel:CGRectMake(110, 35, topBGImageView.width-140, 15) text:@"未开通" font:14 textColor:XZRGB(0xab8a5f)];
    topTitleL.textAlignment = NSTextAlignmentLeft;
    [topBGImageView addSubview:topTitleL];
    
    vipScr = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 73, App_Frame_Width, self.height-73)];
    vipScr.backgroundColor = UIColor.whiteColor;
    vipScr.showsVerticalScrollIndicator = NO;
    vipScr.showsHorizontalScrollIndicator = NO;
    [self addSubview:vipScr];
    
    //171 14
    UIImageView *vipPowerV = [[UIImageView alloc] initWithFrame:CGRectMake((App_Frame_Width-171)/2, 16, 171, 14)];
    vipPowerV.image = [UIImage imageNamed:[self titlePowerImageName]];
    [vipScr addSubview:vipPowerV];
    
    NSArray *imgArr = [self logoImageNameArray];
    NSArray *titleArr = [self logoTitleArray];
    NSArray *subTitleArr = [self logoSubTitleArray];
    CGFloat width = App_Frame_Width/3;
    for (int i = 0; i < imgArr.count; i ++) {
        UIImageView *logo = [[UIImageView alloc] initWithFrame:CGRectMake((i%3)*width, 45+(i/3)*100, width, 40)];
        logo.image = [UIImage imageNamed:imgArr[i]];
        logo.contentMode = UIViewContentModeCenter;
        [vipScr addSubview:logo];
        
        UILabel *titleL = [UIManager initWithLabel:CGRectMake(logo.x, CGRectGetMaxY(logo.frame), logo.width, 20) text:titleArr[i] font:12 textColor:XZRGB(0x333333)];
        [vipScr addSubview:titleL];
        
        UILabel *subTitleL = [UIManager initWithLabel:CGRectMake(logo.x, CGRectGetMaxY(titleL.frame), logo.width, 15) text:subTitleArr[i] font:10 textColor:XZRGB(0x868686)];
        [vipScr addSubview:subTitleL];
    }
    
    //265  120  14
    UIImageView *vipRechargeTitleV = [[UIImageView alloc] initWithFrame:CGRectMake((App_Frame_Width-120)/2, 260, 120, 14)];
    vipRechargeTitleV.image = [UIImage imageNamed:[self titleRechargeImageName]];
    [vipScr addSubview:vipRechargeTitleV];
    
    payListView = [[UIView alloc] initWithFrame:CGRectMake(0, 290, App_Frame_Width, 10)];
    [vipScr addSubview:payListView];
    
    rechargeBtn = [UIManager initWithButton:CGRectMake((App_Frame_Width-345)/2, CGRectGetMaxY(payListView.frame)+30, 345, 45) text:@"立即支付" font:16 textColor:XZRGB(0x653100) normalBackGroudImg:@"vip_btnbg_recharge" highBackGroudImg:nil selectedBackGroudImg:nil];
    [rechargeBtn addTarget:self action:@selector(rechargeButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [vipScr addSubview:rechargeBtn];
    vipScr.contentSize = CGSizeMake(App_Frame_Width, CGRectGetMaxY(rechargeBtn.frame)+50);
}


- (NSString *)topBGImageName {
    if (vipType == 0) {
        return @"vip_bg_title";
    } else {
        return @"svip_bg_title";
    }
}

- (NSString *)topTitleImageName {
    if (vipType == 0) {
        return @"vip_logo_vip";
    } else {
        return @"svip_logo_svip";
    }
}

- (NSString *)titlePowerImageName {
    if (vipType == 0) {
        return @"vip_title_power";
    } else {
        return @"svip_title_power";
    }
}

- (NSArray *)logoImageNameArray {
    if (vipType == 0) {
        return @[@"vip_logo_videochat", @"vip_logo_chat", @"vip_logo_pic", @"vip_logo_video", @"vip_logo_location", @"vip_logo_logo"];
    } else {
        return @[@"svip_logo_vip", @"svp_logo_video", @"svip_logo_picchat", @"svp_logo_logo", @"svip_logo_ visitor"];
    }
}

- (NSArray *)logoTitleArray {
    if (vipType == 0) {
        return @[@"开通获赠金币", @"文字聊天免费", @"私密照片免费", @"私密视频免费", @"优质位置展示", @"尊贵会员标识"];
    } else {
        return @[@"普通VIP所有特权", @"每天免费视频五分钟", @"免费查询附近主播", @"尊贵SVIP会员标识", @"查看访客详情"];
    }
}

- (NSArray *)logoSubTitleArray {
    if (vipType == 0) {
        return @[@"充值另送金币", @"聊得越多 约会成功率越高", @"私密照片免费看", @"私密视频免费看", @"让更多女神关注你", @"让女神更在乎你"];
    } else {
        return @[@"享受普通VIP所有特权", @"相当于每天送你10元钱", @"聊天互动形式更丰富", @"svip专用头像 更受女神偏爱", @"访问过的女神更容易撩"];
    }
}

- (NSString *)titleRechargeImageName {
    if (vipType == 0) {
        return @"vip_title_recharge";
    } else {
        return @"svip_title_recharge";
    }
}


@end

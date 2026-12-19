//
//  NewAnchorDetailSectionHeaderView.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewAnchorDetailSectionHeaderView.h"
#import "YLNetworkInterface.h"
#import "LXTAlertView.h"


@implementation NewAnchorDetailSectionHeaderView
{
    UILabel *nameLabel;
    UIImageView *vipImageView;
    UIView *statusView;
    UIView *statusPoint;
    UILabel *statusLabel;
    UILabel *adressLabel;
    UILabel *idLable;
    UILabel *signLabel;
    UIButton *followBtn;
}

#pragma mark - init
- (instancetype)init {
    self = [super init];
    if (self) {
        self.frame = CGRectMake(0, 0, App_Frame_Width, 90);
        self.backgroundColor = UIColor.clearColor;
        [self setSubViews];
    }
    return self;
}

#pragma mark - UI
- (void)setSubViews {
    _bgView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, 90)];
    _bgView.backgroundColor = UIColor.whiteColor;
    [self addSubview:_bgView];
    
    nameLabel = [UIManager initWithLabel:CGRectZero text:@"昵称" font:0 textColor:XZRGB(0x333333)];
    nameLabel.textAlignment = NSTextAlignmentLeft;
    nameLabel.font = [UIFont boldSystemFontOfSize:20];
    [_bgView addSubview:nameLabel];
    [nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(15);
        make.width.mas_lessThanOrEqualTo(200);
        make.height.mas_equalTo(25);
    }];
    
    // 38 15
    vipImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"near_vip"]];
    vipImageView.clipsToBounds = YES;
    vipImageView.hidden = YES;
    [_bgView addSubview:vipImageView];
    [vipImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self->nameLabel.mas_right).offset(5);
        make.centerY.mas_equalTo(self->nameLabel.mas_centerY);
        make.height.mas_equalTo(15);
        make.width.mas_equalTo(0);
    }];
    
    statusView = [[UIView alloc] init];
    statusView.backgroundColor = XZRGB(0x31df9b);
    statusView.layer.masksToBounds = YES;
    statusView.layer.cornerRadius = 10;
    [_bgView addSubview:statusView];
    [statusView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self->vipImageView.mas_right).offset(5);
        make.centerY.mas_equalTo(self->nameLabel.mas_centerY);
        make.size.mas_equalTo(CGSizeMake(50, 20));
    }];
    
    statusPoint = [[UIView alloc] initWithFrame:CGRectMake(6, 7, 6, 6)];
    statusPoint.backgroundColor = UIColor.whiteColor;
    statusPoint.layer.masksToBounds = YES;
    statusPoint.layer.cornerRadius = 3;
    [statusView addSubview:statusPoint];
    
    statusLabel = [UIManager initWithLabel:CGRectMake(12, 0, 36, 20) text:@"在线" font:13 textColor:UIColor.whiteColor];
    [statusView addSubview:statusLabel];
    
    followBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-60, 0, 50, 50) text:@"" font:14 textColor:XZRGB(0xf42947) normalImg:@"newmessage_btn_follow" highImg:nil selectedImg:@"newmessage_btn_follow_sel"];
    [followBtn addTarget:self action:@selector(followButtonClick) forControlEvents:UIControlEventTouchUpInside];
    [_bgView addSubview:followBtn];
    
    UIImageView *adressLogo = [[UIImageView alloc] initWithFrame:CGRectMake(15, 35, 14, 17)];
    adressLogo.image = [UIImage imageNamed:@"newdetail_adress_img"];
    [_bgView addSubview:adressLogo];
    
    adressLabel = [UIManager initWithLabel:CGRectZero text:@"重庆市" font:13 textColor:XZRGB(0x868686)];
    adressLabel.textAlignment = NSTextAlignmentLeft;
    [_bgView addSubview:adressLabel];
    [adressLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(adressLogo.mas_right).offset(6);
        make.width.mas_lessThanOrEqualTo(100);
        make.centerY.mas_equalTo(adressLogo.mas_centerY);
    }];
    
    idLable = [UIManager initWithLabel:CGRectZero text:@"ID:12345" font:13 textColor:XZRGB(0x868686)];
    idLable.textAlignment = NSTextAlignmentLeft;
    [_bgView addSubview:idLable];
    [idLable mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self->adressLabel.mas_right).offset(30);
        make.width.mas_lessThanOrEqualTo(100);
        make.centerY.mas_equalTo(adressLogo.mas_centerY);
    }];
    
    signLabel = [UIManager initWithLabel:CGRectMake(15, 60, App_Frame_Width-30, 22) text:@"这个人有点懒，还没有写个性签名~" font:13 textColor:XZRGB(0x868686)];
    signLabel.textAlignment = NSTextAlignmentLeft;
    [_bgView addSubview:signLabel];
    
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(0, _bgView.height-2, App_Frame_Width, 2)];
    line.backgroundColor = XZRGB(0xf5f5f5);
    [_bgView addSubview:line];
}

#pragma mark - set data
- (void)setInfoHandle:(godnessInfoHandle *)infoHandle {
    _infoHandle = infoHandle;
    
    nameLabel.text = infoHandle.t_nickName;
    
    if (infoHandle.t_is_vip == 0 || infoHandle.t_is_svip == 0) {
        vipImageView.hidden = NO;
        [vipImageView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(38);
        }];
        if (infoHandle.t_is_svip == 0) {
            vipImageView.image = [UIImage imageNamed:@"near_svip"];
        } else {
            vipImageView.image = [UIImage imageNamed:@"near_vip"];
        }
    } else {
        vipImageView.hidden = YES;
        [vipImageView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(0);
        }];
    }
    
    if (infoHandle.t_onLine == 0) {
        statusLabel.text = @"在线";
        statusView.backgroundColor = XZRGB(0x31df9b);
        statusPoint.backgroundColor = UIColor.whiteColor;
        statusLabel.textColor = UIColor.whiteColor;
    } else if (infoHandle.t_onLine == 1) {
        statusLabel.text = @"在聊";
        statusView.backgroundColor = XZRGB(0xffeaed);
        statusPoint.backgroundColor = XZRGB(0xfe2947);
        statusLabel.textColor = XZRGB(0xfe2947);
    } else {
        statusLabel.text = @"离线";
        statusView.backgroundColor = XZRGB(0xF5F5F5);
        statusPoint.backgroundColor = XZRGB(0x868686);
        statusLabel.textColor = XZRGB(0x868686);
    }
    followBtn.selected = infoHandle.isFollow;
    if (infoHandle.t_city.length > 0 && ![infoHandle.t_city containsString:@"null"]) {
        adressLabel.text = infoHandle.t_city;
    } else {
        adressLabel.text = @"暂无";
    }
    
    idLable.text = [NSString stringWithFormat:@"ID:%d", infoHandle.t_idcard];
    if (infoHandle.t_autograph.length > 0 && ![infoHandle.t_autograph containsString:@"null"]) {
        signLabel.text = infoHandle.t_autograph;
    }
}

#pragma mark - func
- (void)followButtonClick {
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    if (followBtn.selected == NO) {
        [self follow];
    } else {
        [self cancleFollow];
    }
    if (self.followButtonClickBlock) {
        self.followButtonClickBlock(!followBtn.selected);
    }
}

- (void)follow {
    WEAKSELF
    [YLNetworkInterface addAttention:[YLUserDefault userDefault].t_id coverFollowUserId:_infoHandle.t_idcard-10000 block:^(BOOL isSuccess) {
        if (isSuccess) {
            self->followBtn.selected = YES;
            [SVProgressHUD showSuccessWithStatus:@"关注成功"];
            if (weakSelf.followButtonClickBlock) {
                weakSelf.followButtonClickBlock(1);
            }
        }
    }];
}

- (void)cancleFollow {
    WEAKSELF
    [YLNetworkInterface cancelAtttention:[YLUserDefault userDefault].t_id coverFollowUserId:_infoHandle.t_idcard-10000  block:^(BOOL isSuccess) {
        if (isSuccess) {
            self->followBtn.selected = NO;
            [SVProgressHUD showSuccessWithStatus:@"取消关注成功"];
            if (weakSelf.followButtonClickBlock) {
                weakSelf.followButtonClickBlock(0);
            }
        }
    }];
}


@end

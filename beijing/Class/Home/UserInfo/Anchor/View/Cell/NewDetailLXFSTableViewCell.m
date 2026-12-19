//
//  NewDetailLXFSTableViewCell.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewDetailLXFSTableViewCell.h"
#import "BaseView.h"

@implementation NewDetailLXFSTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

#pragma mark - init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = UIColor.whiteColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.clipsToBounds = YES;
        [self setSubViews];
    }
    return self;
}

#pragma mark - UI
- (void)setSubViews {
    UIView *point = [[UIView alloc] initWithFrame:CGRectMake(15, 17, 6, 6)];
    point.backgroundColor = UIColor.blackColor;
    point.layer.masksToBounds = YES;
    point.layer.cornerRadius = 3;
    [self.contentView addSubview:point];
    
    UILabel *titleL = [UIManager initWithLabel:CGRectMake(32, 10, 150, 20) text:@"联系方式" font:16 textColor:XZRGB(0x333333)];
    titleL.textAlignment = NSTextAlignmentLeft;
    [self.contentView addSubview:titleL];
    
    NSArray *imgArr = @[@"newdetail_btn_wechat", @"newdetail_btn_qq", @"newdetail_btn_phone"];
    NSArray *titleArr = @[@"微信", @"QQ", @"手机"];
    NSArray *colorArr = @[XZRGB(0x3cce88), XZRGB(0xebb629), XZRGB(0xfe9fc4)];
    NSArray *bgColorArr = @[XZRGB(0xd2ffea), XZRGB(0xfeee8f), XZRGB(0xfec2db)];
    for (int i = 0; i < 3; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(50+(84+30)*i, 45, 100, 30) text:titleArr[i] font:14 textColor:colorArr[i] normalImg:imgArr[i] highImg:nil selectedImg:nil];
        btn.tag = 300+i;
        btn.backgroundColor = bgColorArr[i];
        btn.layer.masksToBounds = YES;
        btn.layer.cornerRadius = 15;
        btn.enabled = NO;
        btn.alpha = 0.4;
        [btn setImagePosition:0 spacing:5];
        [btn addTarget:self action:@selector(buttonClick:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:btn];
    }
}

- (void)buttonClick:(UIButton *)sender {
    NSInteger index = sender.tag-300;
    if (self.contectButtonClick) {
        self.contectButtonClick(index);
    }
}

- (void)setInfoHandle:(godnessInfoHandle *)infoHandle {
    UIButton *wechatBtn = [self viewWithTag:300];
    UIButton *qqBtn = [self viewWithTag:301];
    UIButton *phoneBtn = [self viewWithTag:302];
    
    wechatBtn.enabled = NO;
    wechatBtn.alpha = 0.4;
    qqBtn.enabled = NO;
    qqBtn.alpha = 0.4;
    phoneBtn.enabled = NO;
    phoneBtn.alpha = 0.4;
    
    if (infoHandle.t_weixin.length > 0 && ![infoHandle.t_weixin containsString:@"null"]) {
        if (infoHandle.anchorSetup.count > 0) {
            NSDictionary *dic = infoHandle.anchorSetup[0];
            int gold = [dic[@"t_weixin_gold"] intValue];
            if (gold > 0) {
                wechatBtn.enabled = YES;
                wechatBtn.alpha = 1;
            }
        }
    }
    
    if (infoHandle.t_qq.length > 0 && ![infoHandle.t_qq containsString:@"null"]) {
        if (infoHandle.anchorSetup.count > 0) {
            NSDictionary *dic = infoHandle.anchorSetup[0];
            int gold = [dic[@"t_qq_gold"] intValue];
            if (gold > 0) {
                qqBtn.enabled = YES;
                qqBtn.alpha = 1;
            }
        }
    }
    
    if (infoHandle.t_phone.length > 0 && ![infoHandle.t_phone containsString:@"null"]) {
        if (infoHandle.anchorSetup.count > 0) {
            NSDictionary *dic = infoHandle.anchorSetup[0];
            int gold = [dic[@"t_phone_gold"] intValue];
            if (gold > 0) {
                phoneBtn.enabled = YES;
                phoneBtn.alpha = 1;
            }
        }
    }
}

@end

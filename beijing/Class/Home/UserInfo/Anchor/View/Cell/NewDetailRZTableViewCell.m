//
//  NewDetailRZTableViewCell.m
//  beijing
//
//  Created by 黎 涛 on 2020/4/14.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "NewDetailRZTableViewCell.h"
#import "BaseView.h"
#import "UIButton+LXMImagePosition.h"

@implementation NewDetailRZTableViewCell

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
        self.clipsToBounds = YES;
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
    
    UILabel *titleL = [UIManager initWithLabel:CGRectMake(32, 10, 150, 20) text:@"认证" font:16 textColor:XZRGB(0x333333)];
    titleL.textAlignment = NSTextAlignmentLeft;
    [self.contentView addSubview:titleL];
    
    NSArray *unselImgArr = @[@"newdetail_sjrz_unsel", @"newdetail_sprz_unsel",@"newdetail_sfrz_unsel"];
    NSArray *selImgArr = @[@"newdetail_sjrz_sel", @"newdetail_sprz_sel",@"newdetail_sfrz_sel"];
    NSArray *titleArr = @[@"手机认证", @"视频认证",@"身份认证"];
    CGFloat width = (App_Frame_Width-30-44)/titleArr.count;
    for (int i = 0; i < titleArr.count; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(15+(width+22)*i, 50, width, 30) text:titleArr[i] font:14 textColor:XZRGB(0x999999) normalImg:unselImgArr[i] highImg:nil selectedImg:selImgArr[i]];
        [btn setTitle:titleArr[i] forState:UIControlStateSelected];
        [btn setTitleColor:XZRGB(0x333333) forState:UIControlStateSelected];
        btn.selected = NO;
        btn.tag = 100+i;
        btn.backgroundColor = XZRGB(0xf5f5f5);
        btn.layer.masksToBounds = YES;
        btn.layer.cornerRadius = 15;
        [btn setImagePosition:0 spacing:5];
        [btn addTarget:self action:@selector(buttonClick:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:btn];
    }
}

- (void)buttonClick:(UIButton *)sender {
    
}

- (void)setInfoHandle:(godnessInfoHandle *)infoHandle {
    UIButton *spBtn = [self.contentView viewWithTag:101];
    UIButton *sjBtn = [self.contentView viewWithTag:100];
    UIButton *sfBtn = nil;
    if (infoHandle.videoIdentity == 1) {
        spBtn.selected = YES;
    } else {
        spBtn.selected = NO;
    }
    
    if (infoHandle.phoneIdentity == 1) {
        sjBtn.selected = YES;
    } else {
        sjBtn.selected = NO;
    }
    
    if (infoHandle.idcardIdentity == 1) {
        sfBtn.selected = YES;
    } else {
        sfBtn.selected = NO;
    }
}


@end

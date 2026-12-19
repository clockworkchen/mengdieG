//
//  BigLivingPeopleListTableViewCell.m
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingPeopleListTableViewCell.h"
#import "BigLivingPeopleListModel.h"

@implementation BigLivingPeopleListTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self == [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = [UIColor whiteColor];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.numberLb = [UIManager initWithLabel:CGRectMake(5, 25, 20, 25) text:@"1" font:15.0f textColor:[UIColor blackColor]];
    _numberLb.font = [UIFont boldSystemFontOfSize:15.0f];
    [self.contentView addSubview:_numberLb];
    
    self.bgView = [[UIView alloc] initWithFrame:CGRectMake(35, 0, 150, 75)];
    [self.contentView addSubview:_bgView];
    
    self.iconImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 15, 45, 45)];
    _iconImageView.backgroundColor = XZRGB(0xebebeb);
    _iconImageView.clipsToBounds = YES;
    _iconImageView.layer.cornerRadius = 22.5f;
    _iconImageView.contentMode = UIViewContentModeScaleAspectFill;
    [_bgView addSubview:_iconImageView];
    
    self.nickNameLb = [UIManager initWithLabel:CGRectMake(50, 15, 95, 20) text:@"昵称" font:15.0f textColor:[UIColor blackColor]];
    _nickNameLb.textAlignment = NSTextAlignmentLeft;
    [_bgView addSubview:_nickNameLb];
    
    UIImageView *lvBgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(50, 42, 28, 15)];
    lvBgImageView.image = IChatUImage(@"godness_top");
    [_bgView addSubview:lvBgImageView];
    
    self.lvLb = [UIManager initWithLabel:CGRectMake(50, 42, 28, 15) text:@"LV1" font:10.0f textColor:[UIColor whiteColor]];
    [_bgView addSubview:_lvLb];
    
    self.vipImageView = [[UIImageView alloc] initWithFrame:CGRectMake(85, 37, 27, 24)];
    _vipImageView.image = IChatUImage(@"fans_novip");
    [_bgView addSubview:_vipImageView];
    
    self.lvImageView = [[UIImageView alloc] initWithFrame:CGRectMake(114, 40, 19, 19)];
    _lvImageView.image = IChatUImage(@"fans_sun");
    [_bgView addSubview:_lvImageView];
    
    self.moneyLb = [UIManager initWithLabel:CGRectMake(185, 25, App_Frame_Width-195, 25) text:@"0贡献值" font:14.0f textColor:[UIColor blackColor]];
    _moneyLb.textAlignment = NSTextAlignmentRight;
    [self.contentView addSubview:_moneyLb];
}

- (void)initWithData:(SLBaseListModel *)listModel {
    BigLivingPeopleListModel *model = (BigLivingPeopleListModel *)listModel;
    _numberLb.text = [NSString stringWithFormat:@"%ld",(long)model.index];
    _nickNameLb.text = model.t_nickName;
    _lvLb.text = [NSString stringWithFormat:@"LV%ld",(long)model.grade];
    _moneyLb.text = [NSString stringWithFormat:@"%ld贡献值",(long)model.total];
    //1000以下 星星 1001- 10000 月亮 10000以上太阳
    if (model.grade == 3) {
        _lvImageView.image = IChatUImage(@"fans_sun");
    } else if (model.grade == 2) {
        _lvImageView.image = IChatUImage(@"fans_moon");
    } else {
        _lvImageView.image = IChatUImage(@"fans_star");
    }
    
    //vip
    if (model.t_is_vip == 0){
        _vipImageView.image = IChatUImage(@"fans_vip");
    }else{
        _vipImageView.image = IChatUImage(@"fans_novip");
    }
    if (model.type == 0) {
        _bgView.x = 35;
        _numberLb.hidden = NO;
        _moneyLb.hidden  = NO;
        if (model.index < 4) {
            _numberLb.textColor = XZRGB(0xAE4FFD);
            _moneyLb.textColor  = XZRGB(0xAE4FFD);
        } else {
            _numberLb.textColor = [UIColor blackColor];
            _moneyLb.textColor  = [UIColor blackColor];
        }
    } else {
        _numberLb.hidden = YES;
        _moneyLb.hidden  = YES;
        _bgView.x = 15;
    }
    
    [_iconImageView sd_setImageWithURL:[NSURL URLWithString:model.t_handImg]];
}

+ (CGFloat)cellHeight:(SLBaseListModel *)listModel {
    return 75.0f;
}

@end

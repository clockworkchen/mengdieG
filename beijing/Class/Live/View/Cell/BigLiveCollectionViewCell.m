//
//  BigLiveCollectionViewCell.m
//  beijing
//
//  Created by yiliaogao on 2019/4/18.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLiveCollectionViewCell.h"

@implementation BigLiveCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 5, self.width, self.height-7)];
    _imageView.backgroundColor = XZRGB(0xebebeb);
    _imageView.clipsToBounds = YES;
    _imageView.layer.cornerRadius = 5.0f;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.contentView addSubview:_imageView];
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectZero];
    bgView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.05];
    [_imageView addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.imageView).offset(0);
        make.bottom.equalTo(self.imageView).offset(0);
        make.size.mas_equalTo(CGSizeMake(self.width, 30));
    }];
    
    self.nickNameLb = [UIManager initWithLabel:CGRectZero text:@"昵称" font:12.0f textColor:[UIColor whiteColor]];
    _nickNameLb.textAlignment = NSTextAlignmentLeft;
    [bgView addSubview:_nickNameLb];
    [_nickNameLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(bgView).offset(2);
        make.top.equalTo(bgView).offset(0);
        make.size.mas_equalTo(CGSizeMake(120, 30));
    }];
    
    
    self.numberLb = [UIManager initWithLabel:CGRectZero text:@"0" font:12.0f textColor:[UIColor whiteColor]];
    _numberLb.textAlignment = NSTextAlignmentRight;
    [bgView addSubview:_numberLb];
    
    [_numberLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(bgView).offset(self.width-55);
        make.top.equalTo(bgView).offset(0);
        make.size.mas_equalTo(CGSizeMake(50, 30));
    }];
    
    self.livingBgView = [[UIView alloc] initWithFrame:CGRectMake(self.width-40, 5, 40, 15)];
    [self.contentView addSubview:_livingBgView];
    _livingBgView.hidden = YES;
    
    UIImageView *bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 40, 15)];
    bgImageView.image = IChatUImage(@"Biglive_living");
    [_livingBgView addSubview:bgImageView];
    
    UILabel *livingLb = [UIManager initWithLabel:CGRectMake(0, 0, 40, 15) text:@"直播中" font:10.0f textColor:[UIColor whiteColor]];
    [_livingBgView addSubview:livingLb];
    
}

- (void)initWithData:(BigLivingListModel *)model {
    _nickNameLb.text = model.t_nickName;
    _numberLb.text = [NSString stringWithFormat:@"%ld人",(long)model.viewerCount];
    if (model.t_is_debut == 0) {
        _livingBgView.hidden = YES;
    } else {
        _livingBgView.hidden = NO;
    }
    [_imageView sd_setImageWithURL:[NSURL URLWithString:model.t_cover_img]];
    
}

@end

//
//  BigLivingInfoView.m
//  beijing
//
//  Created by yiliaogao on 2019/4/23.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingInfoView.h"

@implementation BigLivingInfoView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
  
    }
    return self;
}

- (void)setupUI:(NSDictionary *)dic {
    self.backgroundColor = [UIColor clearColor];
    
    self.userInfo = dic;
    
    UIView *tapView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.width, self.height-228)];
    tapView.backgroundColor = [UIColor clearColor];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(clickedView)];
    [tapView addGestureRecognizer:tap];
    [self addSubview:tapView];
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, self.height-228, self.width, 228)];
    bgView.backgroundColor = [UIColor whiteColor];
    [self addSubview:bgView];
    
    self.imageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.width/2-35, -35, 70, 70)];
    _imageView.backgroundColor = XZRGB(0xebebeb);
    _imageView.clipsToBounds = YES;
    _imageView.layer.cornerRadius = 35.0f;
    _imageView.layer.borderWidth = 2.0f;
    _imageView.layer.borderColor = [UIColor whiteColor].CGColor;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
    _imageView.image = IChatUImage(@"default");
    if ([dic[@"t_handImg"] isKindOfClass:[NSString class]]) {
        NSString *imageUrl = [NSString stringWithFormat:@"%@",dic[@"t_handImg"]];
        if ([imageUrl isEqualToString:@"<null>"] || imageUrl.length == 0) {
            _imageView.image = IChatUImage(@"default");
        } else {
            [_imageView sd_setImageWithURL:[NSURL URLWithString:dic[@"t_handImg"]]];
        }
    }
    [bgView addSubview:_imageView];
    
    self.nickNameLb = [UIManager initWithLabel:CGRectMake(0, 46, self.width/2, 20) text:dic[@"t_nickName"] font:14.0f textColor:XZRGB(0x333333)];
    _nickNameLb.textAlignment = NSTextAlignmentRight;
    [bgView addSubview:_nickNameLb];
    
    UIImageView *ageBgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.width/2+5, 50, 30, 14)];
    ageBgImageView.image = IChatUImage(@"HomePgae_age_bg");
    [bgView addSubview:ageBgImageView];

    NSString *strAge = [NSString stringWithFormat:@"%@",dic[@"t_age"]];
    if ([strAge isEqualToString:@"<null>"] || [strAge isEqualToString:@"0"]) {
        strAge = @"18";
    }
    self.ageLb = [UIManager initWithLabel:CGRectMake(0, 0, 30, 14) text:strAge font:9.0f textColor:[UIColor whiteColor]];
    [ageBgImageView addSubview:_ageLb];
    
    UIImageView *zyBgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(self.width/2+40, 50, 30, 14)];
    zyBgImageView.image = IChatUImage(@"HomePgae_zy_bg");
    [bgView addSubview:zyBgImageView];
    
    self.idLb = [UIManager initWithLabel:CGRectMake(0, 80, self.width/2, 20) text:[NSString stringWithFormat:@"ID:%@",dic[@"t_idcard"]] font:14.0f textColor:XZRGB(0xAE4FFD)];
    _idLb.textAlignment = NSTextAlignmentRight;
    [bgView addSubview:_idLb];
    
    self.cityLb = [UIManager initWithLabel:CGRectMake(self.width/2+15, 80, 150, 20) text:dic[@"t_city"] font:10.0f textColor:XZRGB(0x868686)];
    _cityLb.textAlignment = NSTextAlignmentLeft;
    [bgView addSubview:_cityLb];
    
    NSString *strZhiye = @"网红";
    if ([dic[@"t_vocation"] isEqual:[NSString class]]) {
        strZhiye = dic[@"t_vocation"];
    }
    self.zhiyeLb = [UIManager initWithLabel:CGRectMake(0, 0, 30, 14) text:strZhiye font:9.0f textColor:[UIColor whiteColor]];
    [zyBgImageView addSubview:_zhiyeLb];
    
    NSString *strDesc = @"这个用户太忙，还没来得及签名...";
    if ([dic[@"t_autograph"] isEqual:[NSString class]]) {
        strDesc = dic[@"t_autograph"];
    }
    
    self.descLb = [UIManager initWithLabel:CGRectMake(0, 110, self.width, 20) text:strDesc font:12.0f textColor:XZRGB(0x868686)];
    [bgView addSubview:_descLb];
    
    NSInteger isAnthor = [dic[@"t_role"] integerValue];
    
    self.fansLb = [UIManager initWithLabel:CGRectMake((App_Frame_Width-300)/2, 140, 150, 20) text:[NSString stringWithFormat:@"%@",dic[@"followCount"]] font:12.0f textColor:XZRGB(0x333333)];
    _fansLb.font = [UIFont boldSystemFontOfSize:12.0f];
    [bgView addSubview:_fansLb];
    
    UILabel *faLb = [UIManager initWithLabel:CGRectMake((App_Frame_Width-300)/2, 155, 150, 20) text:@"粉丝" font:12.0f textColor:XZRGB(0x868686)];
    [bgView addSubview:faLb];
    
    
    self.moneyLb = [UIManager initWithLabel:CGRectMake((App_Frame_Width-300)/2+150, 140, 150, 20) text:[NSString stringWithFormat:@"%@",dic[@"totalMoney"]] font:12.0f textColor:XZRGB(0x333333)];
    _moneyLb.font = [UIFont boldSystemFontOfSize:12.0f];
    [bgView addSubview:_moneyLb];
    
    UILabel *mLb = [UIManager initWithLabel:CGRectMake((App_Frame_Width-300)/2+150, 155, 150, 20) text:@"礼物" font:12.0f textColor:XZRGB(0x868686)];
    if (isAnthor == 0) {
        mLb.text = @"送出礼物";
    }
    [bgView addSubview:mLb];
    
    UIButton *jubaoBtn = [UIManager initWithButton:CGRectMake(bgView.width-44, 0, 44, 44) text:@"举报" font:14.0f textColor:XZRGB(0x868686) normalImg:nil highImg:nil selectedImg:nil];
    jubaoBtn.tag = 100;
    [jubaoBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:jubaoBtn];
}

- (void)clickedBtn:(UIButton *)btn {
    if (_delegate && [_delegate respondsToSelector:@selector(didSelectBigLivingInfoViewWithBtn:userId:)]) {
        [_delegate didSelectBigLivingInfoViewWithBtn:btn.tag userId:[_userInfo[@"t_idcard"] integerValue]];
    }
}

- (void)clickedView {
    [self removeFromSuperview];
}

@end

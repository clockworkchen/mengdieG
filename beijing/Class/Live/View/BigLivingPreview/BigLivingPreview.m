//
//  BigLivingPreview.m
//  beijing
//
//  Created by yiliaogao on 2019/4/19.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingPreview.h"
#import "ToolManager.h"

@implementation BigLivingPreview

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.2];
    
    //背景
    UIImageView *bgImageView = [[UIImageView alloc] initWithImage:IChatUImage(@"Biglive_bg")];
    [self addSubview:bgImageView];
    [bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.equalTo(self).offset(0);
        make.bottom.equalTo(self).offset(0);
    }];
    
    
    //关闭
    UIButton *closeBtn = [UIManager initWithButton:CGRectMake(10, SafeAreaTopHeight-30, 44, 44) text:nil font:12.0f textColor:[UIColor whiteColor] normalImg:@"Biglive_close" highImg:nil selectedImg:nil];
    closeBtn.tag = 0;
    [closeBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:closeBtn];
    
    //封面
    self.imageView = [[UIImageView alloc] initWithFrame:CGRectZero];
    _imageView.backgroundColor = XZRGB(0xebebeb);
    _imageView.clipsToBounds = YES;
    _imageView.layer.cornerRadius = 5.0f;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
    [self addSubview:_imageView];
    [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(22);
        make.top.equalTo(closeBtn.mas_bottom).offset(35);
        make.size.mas_equalTo(CGSizeMake(100, 100));
    }];
    
    //呼唤小伙伴来看
    UILabel *lb = [UIManager initWithLabel:CGRectZero text:@"呼唤小伙伴来看" font:12.0f textColor:[UIColor whiteColor]];
    lb.textAlignment = NSTextAlignmentLeft;
    [self addSubview:lb];
    [lb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(22);
        make.top.equalTo(self.imageView.mas_bottom).offset(60);
        make.size.mas_equalTo(CGSizeMake(100, 20));
    }];
    
    NSArray *shareImageNames = @[@"Biglive_share_qq",@"Biglive_share_wx",@"Biglive_share_pyq",@"Biglive_share_qqkj"];
    for (int i = 0; i < [shareImageNames count]; i ++) {
        UIButton *shareBtn = [UIManager initWithButton:CGRectZero text:nil font:12.0f textColor:[UIColor whiteColor] normalImg:shareImageNames[i] highImg:nil selectedImg:nil];
        shareBtn.tag = i+1;
        [shareBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:shareBtn];
        [shareBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).offset(12+55*i);
            make.top.equalTo(lb.mas_bottom).offset(2);
            make.size.mas_equalTo(CGSizeMake(55, 55));
        }];
    }
    
//    //美颜
//    UIButton *meiyanBtn = [UIManager initWithButton:CGRectZero text:nil font:12.0f textColor:[UIColor whiteColor] normalImg:@"Biglive_meiyan" highImg:nil selectedImg:nil];
//    meiyanBtn.tag = BigLivingPreviewBtn_Meiyan;
//    [meiyanBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
//    [self addSubview:meiyanBtn];
//    [meiyanBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self).offset(50);
//        make.bottom.equalTo(self).offset(-130);
//        make.size.mas_equalTo(CGSizeMake(55, 55));
//    }];
//    
//    UILabel *meiyanLb = [UIManager initWithLabel:CGRectZero text:@"美颜美型" font:12.0f textColor:[UIColor whiteColor]];
//    [self addSubview:meiyanLb];
//    [meiyanLb mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self).offset(50);
//        make.bottom.equalTo(self).offset(-120);
//        make.size.mas_equalTo(CGSizeMake(55, 20));
//    }];
//    
//    UIButton *tiezhiBtn = [UIManager initWithButton:CGRectZero text:nil font:12.0f textColor:[UIColor whiteColor] normalImg:@"Biglive_meiyan" highImg:nil selectedImg:nil];
//    tiezhiBtn.tag = BigLivingPreviewBtn_Meiyantiezhi;
//    [tiezhiBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
//    [self addSubview:tiezhiBtn];
//    [tiezhiBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self);
//        make.bottom.equalTo(self).offset(-130);
//        make.size.mas_equalTo(CGSizeMake(55, 55));
//    }];
//    
//    UILabel *tiezhiLb = [UIManager initWithLabel:CGRectZero text:@"动态贴纸" font:12.0f textColor:[UIColor whiteColor]];
//    [self addSubview:tiezhiLb];
//    [tiezhiLb mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self);
//        make.bottom.equalTo(self).offset(-120);
//        make.size.mas_equalTo(CGSizeMake(100, 20));
//    }];
    
    //切换摄像头
    UIButton *changeBtn = [UIManager initWithButton:CGRectZero text:nil font:12.0f textColor:[UIColor whiteColor] normalImg:@"Biglive_change" highImg:nil selectedImg:nil];
    changeBtn.tag = BigLivingPreviewBtn_Change;
    [changeBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:changeBtn];
    [changeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(App_Frame_Width-105);
        make.bottom.equalTo(self).offset(-130);
        make.size.mas_equalTo(CGSizeMake(55, 55));
    }];
    
    UILabel *changeLb = [UIManager initWithLabel:CGRectZero text:@"摄像头" font:12.0f textColor:[UIColor whiteColor]];
    [self addSubview:changeLb];
    [changeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(App_Frame_Width-105);
        make.bottom.equalTo(self).offset(-120);
        make.size.mas_equalTo(CGSizeMake(55, 20));
    }];
    
    UIButton *startBtn = [ToolManager defaultMutableColorButtonWithFrame:CGRectMake((App_Frame_Width-185)/2, APP_Frame_Height-55-50, 185, 50) title:@"开始直播" isCycle:YES];
//    [startBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self);
//        make.bottom.equalTo(self).offset(-55);
//        make.size.mas_equalTo(CGSizeMake(185, 50));
//    }];
    startBtn.tag = BigLivingPreviewBtn_Start;
    [startBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:startBtn];
    
    
    //管理条例
    UILabel *label = [UIManager initWithLabel:CGRectZero text:@"开播默认同意遵守:《直播管理条例》" font:12.0f textColor:[UIColor whiteColor]];
    NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithString:label.text];
    [text addAttribute:NSForegroundColorAttributeName value:XZRGB(0xfe2947) range:[label.text rangeOfString:@"《直播管理条例》"]];
    [label setAttributedText:text];
    label.textAlignment = NSTextAlignmentRight;
    [self addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(20);
        make.bottom.equalTo(self).offset(-20);
        make.size.mas_equalTo(CGSizeMake(240, 20));
    }];
    
    UIButton *helpBtn = [UIManager initWithButton:CGRectZero text:nil font:12.0f textColor:[UIColor clearColor] normalImg:nil highImg:nil
                                      selectedImg:nil];
    helpBtn.tag = BigLivingPreviewBtn_Help;
    [helpBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:helpBtn];
    [helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(20);
        make.bottom.equalTo(self).offset(-20);
        make.size.mas_equalTo(CGSizeMake(240, 20));
    }];
    
    UIView *lineView = [[UIView alloc] initWithFrame:CGRectZero];
    lineView.backgroundColor = [UIColor whiteColor];
    [self addSubview:lineView];
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(label.mas_right).offset(3);
        make.bottom.equalTo(self).offset(-24);
        make.size.mas_equalTo(CGSizeMake(1, 12));
    }];
    
    //联系客户
    UIButton *kefuBtn = [UIManager initWithButton:CGRectZero text:@"联系客服" font:12.0f textColor:XZRGB(0xfe2947) normalImg:nil highImg:nil selectedImg:nil];
    kefuBtn.tag = BigLivingPreviewBtn_Kefu;
    [kefuBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:kefuBtn];
    [kefuBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(label.mas_right).offset(10);
        make.bottom.equalTo(self).offset(-15);
        make.size.mas_equalTo(CGSizeMake(50, 30));
    }];
    
}

- (void)clickedBtn:(UIButton *)btn {
    if (_delegate && [_delegate respondsToSelector:@selector(didSelectBigLivingPreviewWithBtn:)]) {
        [_delegate didSelectBigLivingPreviewWithBtn:btn.tag];
    }
}

@end

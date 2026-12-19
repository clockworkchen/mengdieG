//
//  BigLivingView.m
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingView.h"
#import "YLJsonExtension.h"

@implementation BigLivingView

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
    
    self.backgroundColor = [UIColor clearColor];
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(10, SafeAreaTopHeight-44, 150, 36)];
    bgView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.5];
    bgView.clipsToBounds = YES;
    bgView.layer.cornerRadius = 18.0f;
    [self addSubview:bgView];
    
    self.iconImageView = [[UIImageView alloc] initWithFrame:CGRectMake(2, 2, 32, 32)];
    _iconImageView.backgroundColor = XZRGB(0xebebeb);
    _iconImageView.clipsToBounds = YES;
    _iconImageView.layer.cornerRadius = 16.0f;
    _iconImageView.contentMode = UIViewContentModeScaleAspectFill;
    [bgView addSubview:_iconImageView];
    
    UIButton *iconBtn = [UIManager initWithButton:CGRectMake(2, 2, 32, 32) text:nil font:12.0f textColor:[UIColor clearColor] normalImg:nil highImg:nil selectedImg:nil];
    iconBtn.tag = 107;
    [iconBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:iconBtn];
    
    self.nickNameLb = [UIManager initWithLabel:CGRectMake(37, 2, 75, 15) text:@"昵称" font:11.0f textColor:[UIColor whiteColor]];
    _nickNameLb.textAlignment = NSTextAlignmentLeft;
    [bgView addSubview:_nickNameLb];
    
    self.fansNumberLb = [UIManager initWithLabel:CGRectMake(37, 18, 75, 15) text:@"0" font:14.0f textColor:[UIColor whiteColor]];
    _fansNumberLb.textAlignment = NSTextAlignmentLeft;
    [bgView addSubview:_fansNumberLb];
    
    self.fansBtn = [UIManager initWithButton:CGRectMake(115, 6, 33, 24) text:@"关注" font:10.0f textColor:XZRGB(0xAE4FFD) normalImg:nil highImg:nil selectedImg:nil];
    _fansBtn.backgroundColor = [UIColor whiteColor];
    _fansBtn.clipsToBounds = YES;
    _fansBtn.layer.cornerRadius = 12.0f;
    _fansBtn.tag = 106;
    [_fansBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [bgView addSubview:_fansBtn];
    
    //背景
    UIImageView *bgImageView = [[UIImageView alloc] initWithImage:IChatUImage(@"Biglive_bg")];
    [self addSubview:bgImageView];
    [bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.equalTo(self).offset(0);
        make.bottom.equalTo(self).offset(0);
    }];
    
    UIView *bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-SafeAreaBottomHeight, App_Frame_Width, SafeAreaBottomHeight)];
    bottomView.backgroundColor = [UIColor clearColor];
    [self addSubview:bottomView];
    
    UIButton *msgBtn = [UIManager initWithButton:CGRectMake(10, 6, 150, 36) text:@"说点什么..." font:15.0f textColor:[UIColor whiteColor] normalImg:nil highImg:nil selectedImg:nil];
    msgBtn.titleEdgeInsets = UIEdgeInsetsMake(0, -40, 0, 0);
    msgBtn.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.5];
    msgBtn.clipsToBounds = YES;
    msgBtn.layer.cornerRadius = 18.0f;
    msgBtn.tag = 104;
    [msgBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    [bottomView addSubview:msgBtn];
    
    NSArray *images = @[@"Biglive_gift",@"Biglive_change-1",@"Biglive_share",@"Biglive_cancel"];
    CGFloat xx = App_Frame_Width - 186;
    for (int i = 0; i < [images count]; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(xx+i*44, 2, 44, 44) text:nil font:12.0f textColor:[UIColor clearColor] normalImg:images[i] highImg:nil selectedImg:nil];
        btn.tag = 100+i;
        [btn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:btn];
        if (i == 0) {
            self.giftBtn = btn;
        }
        if (i == 1) {
            self.changeBtn = btn;
        }
    }
    
    [self addSubview:self.msgListVC.view];
    
    [self addSubview:self.livingTextView];
    
    self.userCountBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-54, SafeAreaTopHeight-44, 44, 32) text:@"0" font:12.0f textColor:[UIColor whiteColor] normalImg:nil highImg:nil selectedImg:nil];
    _userCountBtn.backgroundColor = XZRGB(0x403c4b);
    _userCountBtn.clipsToBounds = YES;
    _userCountBtn.layer.cornerRadius = 16.0f;
    _userCountBtn.tag = 105;
    [_userCountBtn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
    
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if ([_livingTextView.textView isFirstResponder]) {
        [self endEditing:YES];
    } else {
        _msgListVC.view.hidden = !_msgListVC.view.hidden;
    }
}

- (void)initWithData:(NSDictionary *)dic {
    _nickNameLb.text = dic[@"t_nickName"];
    _fansNumberLb.text = [NSString stringWithFormat:@"%@",dic[@"followNumber"]];
    NSString *handImg  = [NSString stringWithFormat:@"%@",dic[@"t_handImg"]];
    if (handImg.length > 0 && ![handImg isEqualToString:@"(null)"]) {
        [_iconImageView sd_setImageWithURL:[NSURL URLWithString:dic[@"t_handImg"]]];
    }
    
    
    NSArray *array = dic[@"devoteList"];
    for (int i = 0; i < [array count]; i++) {
        NSDictionary *info = array[i];
        
        UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectMake(170+35*i, SafeAreaTopHeight-44, 30, 30)];
        icon.backgroundColor = XZRGB(0xebebeb);
        icon.clipsToBounds = YES;
        icon.layer.cornerRadius = 15.0f;
        [self addSubview:icon];
        
        UILabel *lb = [UIManager initWithLabel:CGRectMake(icon.x+1, icon.y+20, 28, 12) text:@"0" font:8.0f textColor:[UIColor whiteColor]];
        lb.clipsToBounds = YES;
        lb.layer.cornerRadius = 6.0f;
        [self addSubview:lb];
        
        NSInteger money = [info[@"total"] integerValue];
        if (money > 10000) {
            CGFloat newMoney = money/10000.0;
            lb.text = [NSString stringWithFormat:@"%.2f万",newMoney];
        } else {
            lb.text = [NSString stringWithFormat:@"%ld",(long)money];
        }
        
        if (i == 0) {
            lb.backgroundColor = [UIColor colorWithRed:255/225.0 green:102/255.0 blue:123/255.0 alpha:.7];
        }
        if (i == 1) {
            lb.backgroundColor = [UIColor colorWithRed:255/225.0 green:246/255.0 blue:0/255.0 alpha:.7];
        }
        if (i == 2) {
            lb.backgroundColor = [UIColor colorWithRed:11/225.0 green:202/255.0 blue:233/255.0 alpha:.7];
        }
        if (i > 2) {
            lb.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.5];
        }
        
        
        UIButton *btn = [UIManager initWithButton:CGRectMake(170+35*i, SafeAreaTopHeight-44, 30, 30) text:nil font:12.0f textColor:[UIColor clearColor] normalImg:nil highImg:nil selectedImg:nil];
        btn.backgroundColor = [UIColor clearColor];
        btn.tag = 110;
        [btn addTarget:self action:@selector(clickedBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
        NSString *strImage = info[@"t_handImg"];
        if (strImage.length > 0 && ![strImage isEqualToString:@"(null)"]) {
            [icon sd_setImageWithURL:[NSURL URLWithString:info[@"t_handImg"]]];
        }
        
    }
    
    [self addSubview:_userCountBtn];
    
    if (_isAnthor) {
        _fansBtn.hidden = YES;
        
    } else {
        _changeBtn.hidden = YES;
        _giftBtn.x += 44;
        
        NSInteger isFollow = [dic[@"isFollow"] integerValue];
        if (isFollow == 0) {
            [_fansBtn setTitle:@"关注" forState:UIControlStateNormal];
        } else {
            [_fansBtn setTitle:@"已关注" forState:UIControlStateNormal];
        }
    }
    
    BigLivingMsgListModel *model = [BigLivingMsgListModel new];
    model.isSystemMsg = YES;
    model.isUserJoinRoomMsg = NO;
    model.content  = dic[@"warning"];
    
    [self bigLivingMsgListData:model];
    
}

- (void)bigLivingMsgListData:(BigLivingMsgListModel *)model {
    NSMutableArray *list = [NSMutableArray new];
    [list addObject:model];
    _msgListVC.listArray = list;
    
}

- (void)clickedBtn:(UIButton *)btn {
    if (_delegate && [_delegate respondsToSelector:@selector(didSelectBigLivingViewWithBtn:)]) {
        [_delegate didSelectBigLivingViewWithBtn:btn.tag];
    }
}



- (ChatLivingTextView *)livingTextView {
    if (!_livingTextView) {
        _livingTextView = [[ChatLivingTextView alloc] initWithFrame:CGRectMake(0, self.height, App_Frame_Width, 50)];
    }
    return _livingTextView;
}

- (BigLivingMsgListViewController *)msgListVC {
    if (!_msgListVC) {
        _msgListVC = [[BigLivingMsgListViewController alloc] init];
        _msgListVC.view.frame = CGRectMake(15, APP_Frame_Height-200-SafeAreaBottomHeight, App_Frame_Width-30, 200);
    }
    return _msgListVC;
}

@end

//
//  MansionVoiceViewController.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/6.
//  Copyright © 2020 zhou last. All rights reserved.
//

//-----------------------------------
//没有使用 直接和视频用的一个界面
//-----------------------------------
#import "MansionVoiceViewController.h"

@interface MansionVoiceViewController ()

@end

@implementation MansionVoiceViewController

#pragma mark - vc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self setSubViews];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
}

#pragma mark - setSubViews
- (void)setSubViews {
    UIImageView *bgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    bgImageView.image = [UIImage imageNamed:@"mansion_room_bg"];
    bgImageView.contentMode = UIViewContentModeScaleAspectFill;
    [self.view addSubview:bgImageView];
    
    UILabel *titleLabel = [UIManager initWithLabel:CGRectMake(15, SafeAreaTopHeight-44, App_Frame_Width-100, 44) text:self.titleStr font:16 textColor:UIColor.whiteColor];
    titleLabel.textAlignment = NSTextAlignmentLeft;
    [self.view addSubview:titleLabel];
    
    UIButton *closeBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-44, SafeAreaTopHeight-44, 44, 44) text:@"" font:1 textColor:nil normalImg:@"mansion_room_out" highImg:nil selectedImg:nil];
    [closeBtn addTarget:self action:@selector(closeButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:closeBtn];
}

#pragma mark - func
- (void)closeButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    [self logOutRoom];
}

- (void)logOutRoom {
    [self dismissViewControllerAnimated:YES completion:nil];
}



@end

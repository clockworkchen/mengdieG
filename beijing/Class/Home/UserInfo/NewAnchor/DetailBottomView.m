//
//  DetailBottomView.m
//  beijing
//
//  Created by 黎 涛 on 2020/6/4.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "DetailBottomView.h"
#import "ToolManager.h"
#import "ChatLiveManager.h"
#import "UIButton+LXMImagePosition.h"
#import "LXTAlertView.h"
#import "ChatViewController.h"
#import "ZYGiftRedEnvep.h"
#import "GuardAlertView.h"
#import "YLInsufficientManager.h"

@implementation DetailBottomView
{
    NSString *guardGold;
    NSString *guardId;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.layer.shadowOffset = CGSizeMake(0, 0);
        self.layer.shadowOpacity = 0.3;
        self.layer.shadowColor = UIColor.blackColor.CGColor;
        self.layer.shadowRadius = 4;
        [self setSubViews];
        [self requestGuardDetailIsShowAlert:NO];
    }
    return self;
}

- (void)setSubViews {
    UIView *btnBG = [[UIView alloc] initWithFrame:CGRectMake(App_Frame_Width-190, 7.5, 180, 34)];
    [ToolManager mutableColor:XZRGB(0x23a9fe) end:XZRGB(0xe84cde) isH:YES view:btnBG];
    btnBG.layer.masksToBounds = YES;
    btnBG.layer.cornerRadius = 17;
    [self addSubview:btnBG];
    
    UIButton *videoBtn = [UIManager initWithButton:CGRectMake(0, 0, 180, 34) text:@"与TA视频/语音聊天" font:15 textColor:UIColor.whiteColor normalImg:@"newvideo_btn_video" highImg:nil selectedImg:nil];
    [videoBtn setImagePosition:0 spacing:10];
    [videoBtn addTarget:self action:@selector(videoButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    [btnBG addSubview:videoBtn];
    
    CGFloat width = (App_Frame_Width-190)/4;
    NSArray *imageArr = @[@"detail_btn_chat", @"detail_btn_call", @"detail_btn_gift", @"detail_btn_guard"];
    for (int i = 0; i < imageArr.count; i ++) {
        UIButton *btn = [UIManager initWithButton:CGRectMake(width*i, 0, width, 49) text:@"" font:1 textColor:nil normalImg:imageArr[i] highImg:nil selectedImg:nil];
        btn.tag = 1111+i;
        [btn addTarget:self action:@selector(bottomButtonClick:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btn];
    }
}

#pragma mark - net
- (void)requestGuardDetailIsShowAlert:(BOOL)isShowAlert {
    [YLNetworkInterface getGuardSuccess:^(NSString *giftGold, NSString *giftId) {
        self->guardGold = giftGold;
        self->guardId = giftId;
        if (isShowAlert == YES) {
            [self showGuardAlert];
        }
    }];
}

#pragma matk - func
- (void)bottomButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    NSInteger index = sender.tag-1111;
    if (index == 0) {
        [self chat];
    } else if (index == 1) {
        [self callButtonClick];
    } else if (index == 2) {
        [self sendGift];
    } else if (index == 3) {
        [self guardAnchor];
    }
}

- (void)chat {
    [YLPushManager pushChatViewController:_anchorId otherSex:_infoHandle.t_sex];
}

- (void)callButtonClick {
    if (_infoHandle.isGreet == YES) {
        [SVProgressHUD showInfoWithStatus:@"每天只能打一次招呼"];
        return;
    }
    [SVProgressHUD show];
    [YLNetworkInterface greetToAnchorWithAnchorId:(int)_anchorId success:^{
        [self sendMessage];
    }];
}

- (void)sendMessage {
    TIMConversation *c2cConversation = [[TIMManager sharedInstance] getConversation:TIM_C2C receiver:[NSString stringWithFormat:@"%d", _infoHandle.t_idcard]];
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:@"你好，看了你的资料，我很喜欢，方便聊碰碰吗？"];
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:textElem];
    [c2cConversation sendMessage:msg succ:^(){
        self.infoHandle.isGreet = YES;
        [SVProgressHUD showSuccessWithStatus:@"打招呼成功"];
    }fail:^(int code, NSString * err) {
        [SVProgressHUD dismiss];
        [LXTAlertView alertViewDefaultOnlySureWithTitle:@"失败" message:[NSString stringWithFormat:@"出错了->code:%d,msg:%@",code,err]];
    }];
}

- (void)sendGift {
    [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_anchorId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
        if (isSuccess) {
            [SVProgressHUD showInfoWithStatus:@"礼物赠送成功"];
        }
    }];
}

- (void)guardAnchor {
    if (guardId == nil || guardGold == nil) {
        [self requestGuardDetailIsShowAlert:YES];
        return;
    }
    [self showGuardAlert];
}

- (void)showGuardAlert {
    WEAKSELF;
    GuardAlertView *alertV = [[GuardAlertView alloc] init];
    alertV.sureButtonClick = ^{
        [weakSelf sendGuardGift];
    };
    [alertV showWithGold:guardGold];
}

- (void)sendGuardGift {
    [SVProgressHUD show];
    [YLNetworkInterface userGiveGiftCoverConsumeUserIds:[NSString stringWithFormat:@"%ld", (long)_anchorId] giftId:[guardId intValue] giftNum:1 block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD showSuccessWithStatus:@"守护成功"];
        }else{
            //余额不足
            [[YLInsufficientManager shareInstance] insufficientShow];
        }
    }];
}

- (void)videoButtonClick:(UIButton *)sender {
    sender.enabled = NO;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        sender.enabled = YES;
    });
    if (_infoHandle.t_sex == [YLUserDefault userDefault].t_sex) {
        [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        return;
    }
    [LXTAlertView voiceAlertActionWithId:self.anchorId video:^{
        [[ChatLiveManager shareInstance] getVideoChatAutographWithOtherId:(int)self.anchorId type:1 fail:nil];
    }];
}



@end

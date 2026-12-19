//
//  BigLivingUserViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/4/23.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BigLivingUserViewController.h"
#import "BigLivingPeopleListViewController.h"
#import "YLReportController.h"

#import "BigLivingInfoView.h"
#import "UIAlertCon+Extension.h"
#import "YLValidExtension.h"
#import "BigLivingView.h"
#import "ShareManager.h"
#import "YLJsonExtension.h"
#import "ZYGiftRedEnvep.h"
#import "YLJsonExtension.h"
#import "GiftModel.h"
#import "YLBrushGigft.h"

#import "SVGAParser.h"
#import "SVGAPlayer.h"
#import "BanRecordingManager.h"

@interface BigLivingUserViewController ()
<
BigLivingViewDelegate,
BigLivingPeopleListViewControllerDelegate,
BigLivingInfoViewDelegate,
SVGAPlayerDelegate
>


//主窗口
@property (nonatomic, strong) UIImageView   *windowBigImageView;

@property (nonatomic, strong) BigLivingPeopleListViewController *peopleListVC;

@property (nonatomic, strong) BigLivingView     *bigLivingView;

@property (nonatomic, strong) UIImageView       *anthorLeaveBgImageView;

@property (nonatomic, strong) UILabel           *anthorLeaveLb;

@property (nonatomic, strong) NSDictionary      *anthorInfo;

@property (nonatomic, copy)   NSDictionary      *roomInfo;

@property (nonatomic, copy)   NSString          *nickName;

@property (nonatomic, copy)   NSString          *headUrl;

@property (nonatomic, strong) UIImageView       *userIconImageView;

@property (nonatomic, assign) NSInteger          nFollow;

@property (nonatomic, copy) NSString            *jionRoomLastTime;

@property (nonatomic, strong) TIMConversation   *grpConversation;

//礼物特效
@property (nonatomic, strong) SVGAParser    *parser;
@property (nonatomic, strong) SVGAPlayer    *player;


@end

@implementation BigLivingUserViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    //键盘通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardHide:) name:UIKeyboardWillHideNotification object:nil];
    
    //房间人数信息通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(setupBigRoomNumber:) name:@"BigRoomUserCountNotification" object:nil];
    
    //收到新消息的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
    
    [self setupUI];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [YLUserDefault saveConnet:YES];
    
    [self.navigationController setNavigationBarHidden:YES];
    
    [[BanRecordingManager shareManager] addBanScreenRecordingNotification];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];

    [YLUserDefault saveConnet:NO];
    
    [[BanRecordingManager shareManager] removeBanScreenRecordingNotification];
}

#pragma mark -- UI
- (void)setupUI {
    self.view.backgroundColor = [UIColor whiteColor];
    
    
    self.windowBigImageView.image = IChatUImage(@"Biglive_loading");
    [self.view addSubview:_windowBigImageView];
    
    [self.view addSubview:self.anthorLeaveBgImageView];
    [self.view addSubview:self.anthorLeaveLb];
    _anthorLeaveBgImageView.hidden = YES;
    _anthorLeaveLb.hidden = YES;
    
    [self getDataWithPerson];
    
    [self getDataWithRoomInfo];
    
    self.player = [[SVGAPlayer alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    _player.delegate = self;
    _player.loops = 1;
    _player.clearsAfterStop = YES;
    _player.userInteractionEnabled = NO;
    [self.view addSubview:_player];
    
    self.parser = [[SVGAParser alloc] init];
    

}

#pragma mark -- Net
- (void)getDataWithPerson {
    
    [YLNetworkInterface index:[YLUserDefault userDefault].t_id block:^(personalCenterHandle *handle) {
        self.nickName = handle.nickName;
        self.headUrl  = handle.handImg;
        self.userIconImageView = [UIImageView new];
        [self.userIconImageView sd_setImageWithURL:[NSURL URLWithString:self.headUrl]];
    }];
}

- (void)getDataWithRoomInfo {
    [YLNetworkInterface getBigRoomInfoWithUserId:[YLUserDefault userDefault].t_id anchorId:_anthorId block:^(NSDictionary *dic) {
        if (dic) {
            //加入聊天室
            NSString *group = [NSString stringWithFormat:@"%ld",(long)self.chatRoomId];
            [[TIMGroupManager sharedInstance] joinGroup:group msg:nil succ:^{
                
            } fail:^(int code, NSString *msg) {
                NSLog(@"%@",msg);
            }];
            
            self.grpConversation = [[TIMManager sharedInstance] getConversation:TIM_GROUP receiver:group];
            
            self.roomInfo = dic;
            
            if (!self.bigLivingView) {
                [self.view addSubview:self.bigLivingView];
            }
            self.nFollow  = [dic[@"isFollow"] integerValue];
            [self.bigLivingView initWithData:dic];
            
            WEAKSELF
            self.bigLivingView.livingTextView.ClickedSendBtnBlock = ^(NSString *content) {
                [weakSelf sendIMText:content];
            };
            
            if ([dic[@"isDebut"] integerValue] == 1) {
                
                [self loginTTTCloud];
                
            } else {
                self.anthorLeaveLb.text = @"主播正在赶来的路上";
                self.anthorLeaveLb.hidden = NO;
            }
            
            //记录当前时间戳
            NSDate* date = [NSDate dateWithTimeIntervalSinceNow:0];
            
            NSTimeInterval time =[date timeIntervalSince1970];
            
            self.jionRoomLastTime = [NSString stringWithFormat:@"%.0f", time*1000];
            
        }
    }];
}

- (void)getDataWithBigRoomUserInfo:(NSInteger)userId {
    [YLNetworkInterface getBigRoomUserInfoWithUserId:userId block:^(NSDictionary *dic) {
        if (self.anthorId == userId) {
            //是主播
            self.anthorInfo = dic;
            [self showInfoView:dic];
        } else {
            [self showInfoView:dic];
        }
    }];
}

- (void)postDataLogoutRoom {
    [self dismissViewControllerAnimated:YES completion:nil];
    
    NSString *group = [NSString stringWithFormat:@"%ld",(long)self.chatRoomId];
    [[TIMGroupManager sharedInstance] quitGroup:group succ:nil fail:nil];
    
    [YLNetworkInterface userLoOutBigRoom:^(BOOL isSuccess) {

    }];
}

- (void)postDataWithFollow {

    [YLNetworkInterface addAttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_anthorId block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD showInfoWithStatus:@"关注成功"];
            self.nFollow = 1;
            [self.bigLivingView.fansBtn setTitle:@"已关注" forState:UIControlStateNormal];
        }
    }];
}

- (void)postDataWithFollowed {

    [YLNetworkInterface cancelAtttention:[YLUserDefault userDefault].t_id coverFollowUserId:(int)_anthorId  block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD showInfoWithStatus:@"取消关注"];
            self.nFollow = 0;
            [self.bigLivingView.fansBtn setTitle:@"关注" forState:UIControlStateNormal];
        }
        
    }];
}

- (void)sendIMText:(NSString *)text {
    TIMTextElem *textElem = [[TIMTextElem alloc] init];
    [textElem setText:text];
    
    TIMMessage *msg = [[TIMMessage alloc] init];
    [msg addElem:textElem];
    
    [self.grpConversation sendMessage:msg succ:^(){
        
        [self updateMessage:msg];
        
    }fail:^(int code, NSString * err) {
        NSString *error = [NSString stringWithFormat:@"出错了->code:%d,msg:%@",code,err];
        [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:error alertControllerSheetActionTitles:nil alertControllerSureActionTitle:nil alertControllerCancelActionTitle:@"知道了" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:nil alertControllerAlertCancelActionBlock:nil];
    }];
    
}

- (void)updateMessage:(TIMMessage *)msg {
    
    __block NSString *strNickName = nil;
    //上报已读
    [self.grpConversation setReadMessage:nil succ:nil fail:nil];
    
    //获取发送消息用户的个人信息
    TIMUserProfile *user = [[TIMFriendshipManager sharedInstance] queryUserProfile:msg.sender];
    if (user) {
        strNickName = user.nickname;
    } else {
        //获取用户信息
        [[TIMFriendshipManager sharedInstance] getUsersProfile:@[msg.sender] forceUpdate:YES succ:^(NSArray<TIMUserProfile *> *profiles) {
            
            TIMUserProfile *file = [profiles firstObject];
            strNickName = file.nickname;
            
        } fail:^(int code, NSString *msg) {
            
        }];
    }
    
    if (strNickName.length == 0) {
        strNickName = [NSString stringWithFormat:@"聊友:%@",msg.sender];
    }
    
    int cnt = [msg elemCount];
    for (int i = 0; i < cnt; i++) {
        TIMElem *elem = [msg getElem:i];
        
        //文字消息
        if ([elem isKindOfClass:[TIMTextElem class]]) {
            TIMTextElem *textElem = (TIMTextElem *)elem;
            
            BigLivingMsgListModel *model = [BigLivingMsgListModel new];
            model.isSystemMsg = NO;
            model.isUserJoinRoomMsg = NO;
            model.nickName = strNickName;
            model.content  = textElem.text;
            
            [_bigLivingView bigLivingMsgListData:model];
        }
        
    }
    
}
- (void)loginTTTCloud {
    [SVProgressHUD showWithStatus:@"努力加载中..."];
}


#pragma mark -- Cust Delegate
- (void)didSelectBigLivingViewWithBtn:(NSInteger)btnTag {
    switch (btnTag) {
        case 100:
            //礼物
            [self showGiftView];
            break;
        case 101:
            //切换摄像头
            break;
        case 102:
            //分享
        {
            NSString *shareTitle = [NSString stringWithFormat:@"我在看【%@】直播,欢迎您来观看...",_bigLivingView.nickNameLb.text];
            NSString *shareContent = @"精彩不容错过，快来围观...";
            [[ShareManager shareInstance] shareWithTitle:shareTitle content:shareContent image:_bigLivingView.iconImageView.image url:nil];
        }
            break;
        case 103:
            //关闭
            [self postDataLogoutRoom];
            break;
        case 104:
            //发消息
            [_bigLivingView.livingTextView.textView becomeFirstResponder];
            break;
        case 105:
            //在线人数
            self.peopleListVC.view.hidden = NO;
            _peopleListVC.anthorId = _anthorId;
            [_peopleListVC.menuView setupSelectedBtnTag:1];
            [_peopleListVC.onlinePeopleListArray removeAllObjects];
            [_peopleListVC.moneyPeopleListArray removeAllObjects];
            _peopleListVC.onlinePeopleListPage = 1;
            _peopleListVC.moneyPeopleListPage  = 1;
            [_peopleListVC getDataWithOnlinePeopleList];
            break;
        case 106:
            //关注
            if (_nFollow == 0) {
                [self postDataWithFollow];
            } else {
                [self postDataWithFollowed];
            }
            break;
        case 107:
            //主播资料
            if (_anthorInfo) {
                [self showInfoView:_anthorInfo];
            } else {
                [self getDataWithBigRoomUserInfo:_anthorId];
            }
            break;
        case 110:
            //贡献榜
            self.peopleListVC.view.hidden = NO;
            _peopleListVC.anthorId = _anthorId;
            [_peopleListVC.menuView setupSelectedBtnTag:0];
            [_peopleListVC.onlinePeopleListArray removeAllObjects];
            [_peopleListVC.moneyPeopleListArray removeAllObjects];
            _peopleListVC.moneyPeopleListPage  = 1;
            _peopleListVC.onlinePeopleListPage = 1;
            [_peopleListVC getDataWithMoneyPeopleList];
            break;
        default:
            break;
    }
}

- (void)didSelectTableCellWithUser:(NSInteger)userId {
    [self getDataWithBigRoomUserInfo:userId];
}

- (void)didSelectBigLivingInfoViewWithBtn:(NSInteger)btnTag userId:(NSInteger)userId {
    switch (btnTag) {
        case 100:
            //举报
            [self pushReportVC:userId];
            break;
            
        default:
            break;
    }
}

- (void)pushReportVC:(NSInteger)godId {
    YLReportController *reportVC = [YLReportController new];
    reportVC.title = @"举报";
    reportVC.godId = (int)godId;
    [self.navigationController pushViewController:reportVC animated:YES];
}

- (void)showGiftView {
    //获取im数据
    
    [[ZYGiftRedEnvep shareInstance] giftViewTap:(int)_anthorId hiddenReward:NO target:self block:^(BOOL isSuccess, NSString * _Nonnull name,NSString *giftUrl,NSString *gifUrl,int giftId,int coins) {
        if (isSuccess) {
            NSDictionary *dic = @{};
            if ([name isEqualToString:@"[红包]"]) {
                dic = @{@"type":@"0",@"gold_number":[NSNumber numberWithInt:coins],@"nickName":[NSString stringWithFormat:@"%@", self.nickName],@"headUrl":[NSString stringWithFormat:@"%@", self.headUrl]};
                
                [self brushGift:self.userIconImageView.image giftImage:[UIImage imageNamed:@"gift_coin"] name:self.nickName giftName:[NSString stringWithFormat:@"%d个【金币】",coins] userId:[NSString stringWithFormat:@"%d",giftId]];
                
                
            } else {
                dic = @{@"type":@"1",@"gift_id":[NSNumber numberWithInt:giftId],@"gift_name":name,@"gift_still_url":giftUrl,@"gift_gif_url":gifUrl,@"gold_number":[NSNumber numberWithInt:coins],@"nickName":[NSString stringWithFormat:@"%@", self.nickName],@"headUrl":[NSString stringWithFormat:@"%@", self.headUrl]};
                
                UIImageView *giftImageView = [UIImageView new];
                [giftImageView sd_setImageWithURL:[NSURL URLWithString:giftUrl] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    
                    [self brushGift:self.userIconImageView.image giftImage:image name:self.nickName giftName:[NSString stringWithFormat:@"1个%@",name] userId:[NSString stringWithFormat:@"%d",giftId]];
                    
                    [giftImageView removeFromSuperview];
                }];
                
                [self playGiftAnimation:gifUrl];
            }
            
            NSString *jsonStr = [YLJsonExtension jsonStrWitNSDictonary:dic];
            NSData *data =[jsonStr dataUsingEncoding:NSUTF8StringEncoding];
            
            //发送消息
            TIMCustomElem *customElem = [[TIMCustomElem alloc] init];
            [customElem setData:data];
            
            TIMMessage *msg = [[TIMMessage alloc] init];
            [msg addElem:customElem];
            
            TIMOfflinePushInfo *pushInfo = [[TIMOfflinePushInfo alloc] init];
            pushInfo.desc = @"打赏了你一个礼物，快去看看吧";
            [msg setOfflinePushInfo:pushInfo];
            
            [self.grpConversation sendMessage:msg succ:^(){
                
            }fail:^(int code, NSString * err) {
                
            }];
        }
    }];
}

- (void)brushGift:(UIImage *)headImage giftImage:(UIImage *)giftImage name:(NSString *)name giftName:(NSString *)giftName userId:(NSString *)userId {
    GiftModel *model = [[YLBrushGigft sharedInstance] modelHeadImage:headImage name:name giftName:giftName gifImage:giftImage];
    [[YLBrushGigft sharedInstance] brushUserId:userId model:model view:[UIApplication sharedApplication].keyWindow];
}

- (void)showInfoView:(NSDictionary *)dic {
    BigLivingInfoView *infoView = [[BigLivingInfoView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    infoView.delegate = self;
    [infoView setupUI:dic];
    [self.view addSubview:infoView];
}

#pragma mark -- Delegate
- (void)playGiftAnimation:(NSString *)gifUrl {
    [self.parser parseWithURL:[NSURL URLWithString:gifUrl] completionBlock:^(SVGAVideoEntity * _Nullable videoItem) {
        if (videoItem != nil) {
            self.player.videoItem = videoItem;
            [self.player startAnimation];
        }
    } failureBlock:nil];
}



#pragma mark -- Notification
- (void)setupBigRoomNumber:(NSNotification *)notification {
    NSString *str  = notification.object;
    NSArray *array = [str componentsSeparatedByString:@",|_"];
    if (!_bigLivingView) {
        [self.view addSubview:self.bigLivingView];
    }
    [_bigLivingView.userCountBtn setTitle:[array firstObject] forState:UIControlStateNormal];
    
    BigLivingMsgListModel *model = [BigLivingMsgListModel new];
    model.isSystemMsg = YES;
    model.isUserJoinRoomMsg = YES;
    model.content  = [array lastObject];
    
    [_bigLivingView bigLivingMsgListData:model];
    
}

- (void)receiveMessage:(NSNotification *)notification {
    
    NSMutableArray *array = [[notification userInfo] objectForKey:@"receive_msg_info_key"];
    TIMMessage *msg = array.firstObject;
    
    __block NSString *strNickName = nil;
    __block NSString *faceImageUrl= nil;
    //获取发送消息用户的个人信息
    TIMUserProfile *user = [[TIMFriendshipManager sharedInstance] queryUserProfile:msg.sender];
    if (user) {
        strNickName = user.nickname;
        faceImageUrl= user.faceURL;
    } else {
        //获取用户信息
        [[TIMFriendshipManager sharedInstance] getUsersProfile:@[msg.sender] forceUpdate:YES succ:^(NSArray<TIMUserProfile *> *profiles) {
            
            TIMUserProfile *file = [profiles firstObject];
            strNickName = file.nickname;
            faceImageUrl= file.faceURL;
            
        } fail:^(int code, NSString *msg) {
            
        }];
    }
    
    
    TIMConversation *conver = [msg getConversation];
    if ([conver getType] == TIM_GROUP) {
        TIMElem *elem = [msg getElem:0];
        if ([elem isKindOfClass:[TIMCustomElem class]]) {
            //收到礼物
            TIMCustomElem *customElem = (TIMCustomElem *)elem;
            NSString *jsonStr  = [[NSString alloc] initWithData:customElem.data encoding:NSUTF8StringEncoding];
            if ([jsonStr hasPrefix:@"serverSend&&"]) {
                jsonStr = [jsonStr stringByReplacingOccurrencesOfString:@"serverSend&&" withString:@"{"];
            }
            NSDictionary *dic = [YLJsonExtension dictionaryWithJsonString:jsonStr];
            NSString *type = dic[@"type"];
            if ([type isEqualToString:@"0"] || [type isEqualToString:@"1"]) {
                UIImageView *iconImageView = [UIImageView new];
                
                [iconImageView sd_setImageWithURL:[NSURL URLWithString:faceImageUrl] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                    
                    UIImageView *giftImageView = [UIImageView new];
                    [giftImageView sd_setImageWithURL:[NSURL URLWithString:dic[@"gift_still_url"]] completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                        [self brushGift:iconImageView.image giftImage:image name:strNickName giftName:[NSString stringWithFormat:@"1个%@",dic[@"gift_name"]] userId:dic[@"gift_id"]];
                        
                        [giftImageView removeFromSuperview];
                        [iconImageView removeFromSuperview];
                    }];
                    
                }];
                
                
                [self playGiftAnimation:dic[@"gift_gif_url"]];
            }
            
        } else {
            //更新消息
            [self updateMessage:msg];
        }
    }
    
    
}


- (void)keyboardShow:(NSNotification *)note {
    CGRect keyBoardRect = [note.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat deltaY = keyBoardRect.size.height;
    [UIView animateWithDuration:[note.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue] animations:^{
        
        self.bigLivingView.livingTextView.y = APP_Frame_Height-50-deltaY;
    }];
    
}

- (void)keyboardHide:(NSNotification *)note {
    [UIView animateWithDuration:[note.userInfo[UIKeyboardAnimationDurationUserInfoKey] floatValue] animations:^{
        self.bigLivingView.livingTextView.y = self.bigLivingView.height;
    }];
    
}


#pragma mark -- Lazy load
- (BigLivingView *)bigLivingView {
    if (!_bigLivingView) {
        _bigLivingView = [[BigLivingView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
        _bigLivingView.delegate = self;
    }
    return _bigLivingView;
}

- (BigLivingPeopleListViewController *)peopleListVC {
    if (!_peopleListVC) {
        _peopleListVC = [[BigLivingPeopleListViewController alloc] init];
        _peopleListVC.view.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
        _peopleListVC.delegate = self;
        [self.view addSubview:_peopleListVC.view];
    }
    return _peopleListVC;
}

- (UIImageView *)windowBigImageView {
    if (!_windowBigImageView) {
        _windowBigImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _windowBigImageView;
}

- (UIImageView *)anthorLeaveBgImageView {
    if (!_anthorLeaveBgImageView) {
        _anthorLeaveBgImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
    }
    return _anthorLeaveBgImageView;
}


- (UILabel *)anthorLeaveLb {
    if (!_anthorLeaveLb) {
        _anthorLeaveLb = [UIManager initWithLabel:CGRectMake(0, 0, App_Frame_Width, 30) text:@"主播离开了直播间" font:16.0f textColor:[UIColor whiteColor]];
        _anthorLeaveLb.center = self.view.center;
    }
    return _anthorLeaveLb;
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end

//
//  YLMessageController.m
//  beijing
//
//  Created by zhou last on 2018/6/15.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLMessageController.h"
#import "messageCell.h"
#import "YLMessageDetailController.h"
#import "YLNetworkInterface.h"
#import "YLUserDefault.h"
#import "msglistHandle.h"
#import "NSString+Extension.h"
#import <UIImageView+WebCache.h>
#import <SVProgressHUD.h>
#import "UIAlertCon+Extension.h"
#import "YLConverseHistoryController.h"
#import "DefineConstants.h"
#import "YLJsonExtension.h"
#import "JChatConstants.h"
#import "MessageListTableViewCell.h"
#import "MessageHeaderView.h"
#import <MJRefresh.h>
#import "YLZegoIM.h"
#import "YLZegoSession.h"

@interface YLMessageController ()
{
    NSMutableArray *msgListArray;//消息列表
    NSString *systemContent;//系统消息最后一条消息
    int systemUnReadCount;//系统消息未读消息数
    
    MessageHeaderView *headerView;
}

@property (weak, nonatomic) IBOutlet UITableView *msgTableView;

///会话数组
@property (nonatomic, copy)   NSArray            *conversationArray;

@end

@implementation YLMessageController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES];
    
    [self getDataWithSystemMsg];
    
    
    if ([YLZegoIM shared].loggedIn || [YLZegoSession shared].imUsesZego) {
        [self getDataWithMsgList];
    } else if ([[TIMManager sharedInstance] getLoginStatus] != 1) {
        [SLHelper TIMLoginSuccess:^{
            [self getDataWithMsgList];
        } fail:nil];
    } else {
        [self getDataWithMsgList];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.extendedLayoutIncludesOpaqueBars = YES;
    
    if (@available(iOS 11.0, *)) {
        _msgTableView.frame = CGRectMake(0, SafeAreaTopHeight, App_Frame_Width, APP_Frame_Height-SafeAreaBottomHeight-SafeAreaTopHeight);
    } else {
        _msgTableView.frame = CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height);
    }
    
    headerView = [[MessageHeaderView alloc] init];
    _msgTableView.tableHeaderView = headerView;
    _msgTableView.tableFooterView = [UIView new];
    WEAKSELF;
    _msgTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        [weakSelf getDataWithMsgList];
    }];
    
    //删除
    [self delAllMsgSet];
    msgListArray = [NSMutableArray array];
    [self getDataWithMsgList];
    
    //注册通知
    //收到新消息的通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:@"receive_msg_notification" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveMessage:) name:YLZegoIMDidReceiveMessageNotification object:nil];
    
    BOOL isShowedMessageAlert = [[NSUserDefaults standardUserDefaults] boolForKey:@"ISSHOWEDMESSAGEALERT"];
    if (!isShowedMessageAlert) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"ISSHOWEDMESSAGEALERT"];
        TextAlertView *alert = [[TextAlertView alloc] initWithTitle:@"碰碰官方"];
        NSString *content;
        if ([YLUserDefault userDefault].t_sex == 0) {
            content = @"        女神您好,欢迎加入碰碰交友!请不要使用过外挂脚本对男用户实行轰炸式拨打视频和发消息,这样会让男用户对您造成反感,而不但不接听您的视频还会把您加入黑名单!请规范的手动发一些正规的招呼和情感话题以此来吸引男用户,效果会更好哦!请不要频繁的发送露骨的招呼,碰碰平台祝您月入万元以上!";
            [alert setContentWithString:content];
        } else {
            content = @"        男神你好，本平台是绿色交友平台，倡导文明健康的聊天内容，如你在使用过程中发现有人利用本平台对你发送违规信息，请向客服投诉。特别提醒：任何以【可线下约会见面】为由要求打赏礼物或者添加微信、QQ等第三方工具发红包的均是骗子。一旦脱离平台的监管造成经济损失均有由用户自行负责！严禁未成年人使用本平台，如果你还未满十八周岁，请主动卸载本软件。";
            NSMutableAttributedString *attri = [[NSMutableAttributedString alloc] initWithString:content];
            [attri addAttribute:NSFontAttributeName value:[UIFont boldSystemFontOfSize:17] range:NSMakeRange(74, 44)];
            [attri addAttribute:NSForegroundColorAttributeName value:UIColor.redColor range:NSMakeRange(74, 44)];
            [alert setContentWithAttibutedString:attri];
        }
    }
}

#pragma mark - 删除按钮
- (void)delAllMsgSet{
    //自定义View
//    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0.0, 0.0, 40.0, 40.0)];
//    //自定义按钮
//    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
//    btn.frame = view.bounds;
//    [btn setTitle:@"清空" forState:UIControlStateNormal];
//    [btn setTitleColor:XZRGB(0xfe2947) forState:UIControlStateNormal];
//    [btn.titleLabel setFont:PingFangSCFont(15)];
//    [btn addTarget:self action:@selector(delAllMsgList) forControlEvents:UIControlEventTouchUpInside];
//    [view addSubview:btn];
//    //自定义Item
//    UIBarButtonItem *barItem = [[UIBarButtonItem alloc] initWithCustomView:view];
//    self.navigationItem.rightBarButtonItem = barItem;
    
    UIView *nav = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, SafeAreaTopHeight)];
    nav.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:nav];
    
    UILabel *titleLabel = [UIManager initWithLabel:CGRectMake(0, SafeAreaTopHeight-44, 80, 44) text:@"消息" font:24 textColor:XZRGB(0x3f3b48)];
    titleLabel.font = [UIFont boldSystemFontOfSize:24];
    [nav addSubview:titleLabel];
    
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(titleLabel.x+titleLabel.width/2-4, nav.height-4, 8, 4)];
    line.backgroundColor = XZRGB(0x3f3b48);
    line.layer.masksToBounds = YES;
    line.layer.cornerRadius = 2;
    [nav addSubview:line];
    
    UIButton *deleteBtn = [UIManager initWithButton:CGRectMake(App_Frame_Width-60, SafeAreaTopHeight-44, 60, 44) text:@"清空" font:16 textColor:XZRGB(0xfe2947) normalImg:nil highImg:nil selectedImg:nil];
    [deleteBtn addTarget:self action:@selector(delAllMsgList) forControlEvents:UIControlEventTouchUpInside];
    [nav addSubview:deleteBtn];
}

#pragma mark - 一键删除
- (void)delAllMsgList
{
    [UIAlertCon_Extension alertViewDel:@"您确定要删除所有的聊天记录吗?" type:UIAlertControllerStyleAlert controller:self delSel:^(UIAlertAction *okSel) {
        for (int index = 0; index < self->msgListArray.count; index ++) {
            MessageListModel *model = self->msgListArray[index];
            if ([YLZegoIM shared].loggedIn || [YLZegoSession shared].imUsesZego) {
                [[YLZegoIM shared] deleteConversationWithPeerUserId:model.userId - 10000];
            } else {
                [[TIMManager sharedInstance] deleteConversationAndMessages:TIM_C2C receiver:[NSString stringWithFormat:@"%ld",(long)model.userId]];
            }
            [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"MESSAGE_LOCAL_IDENT"];
        }
        [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
        [self->msgListArray removeAllObjects];
        [self.msgTableView reloadData];
    }];
}

#pragma mark - 获取系统消息
- (void)getDataWithSystemMsg {
    //系统消息
    [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
    [YLNetworkInterface getUnreadMessage:[YLUserDefault userDefault].t_id block:^(int unreadMsg, NSString *content, int mansionCount) {
        [self->headerView setSystemNum:unreadMsg];
//        [self->headerView setSystemContent:content];
        [self->headerView setMansionCount:mansionCount];
    }];
}

#pragma mark - 获取im消息
- (void)getDataWithMsgList {
    if ([YLZegoIM shared].loggedIn || [YLZegoSession shared].imUsesZego) {
        [_msgTableView.mj_header endRefreshing];
        [[YLZegoIM shared] conversations:^(NSArray<YLZegoIMConversation *> *items) {
            [self->msgListArray removeAllObjects];
            for (YLZegoIMConversation *item in items) {
                MessageListModel *model = [MessageListModel new];
                model.isTextMessage = YES;
                model.userId = item.peerUserId;
                MessageListDataModel *data = [MessageListDataModel new];
                data.msgText = item.lastText ?: @"";
                data.nickName = [NSString stringWithFormat:@"聊友:%ld", (long)item.peerUserId];
                data.unReadMsgCount = item.unread;
                data.timestamp = item.timestamp;
                model.dataModel = data;
                [self->msgListArray addObject:model];
            }
            [self.msgTableView reloadData];
        }];
        return;
    }
    _conversationArray = [[TIMManager sharedInstance] getConversationList];
    [_msgTableView.mj_header endRefreshing];
    if ([_conversationArray count] == 0) {
        
        return;
    }
    
    [msgListArray removeAllObjects];
    for (int i = 0; i < [_conversationArray count]; i++) {
        TIMConversation *conversation = _conversationArray[i];
        //获取identifier
        NSString *identifier = [NSString stringWithFormat:@"%@", [conversation getReceiver]];
        //如果小于10001 则不是正确的会话
        
        if ([identifier integerValue] < 10001 || conversation.getType != 1 || [identifier containsString:@"null"]) {
            continue;
        }else {
            MessageListModel *model = [MessageListModel new];
            model.isTextMessage = YES;
            model.userId = [identifier integerValue];
            model.dataModel = [[MessageListDataModel alloc] initWithConversation:conversation];
            if (model.dataModel.nickName.length == 0 || [model.dataModel.nickName isEqualToString:@"(null)"]) {
//                i--;
                model.dataModel.nickName = [NSString stringWithFormat:@"聊友:%@",identifier];
//                continue;
            }
            
            if (![msgListArray containsObject:model]) {
                [msgListArray addObject:model];
            }
            [self.msgTableView reloadData];
        }
    }
}

#pragma mark ---- tableView
- (nonnull UITableViewCell *)tableView:(nonnull UITableView *)tableView cellForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    MessageListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MessageListTableViewCell"];
    if (!cell){
        cell = [[MessageListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"MessageListTableViewCell"];
    }
    MessageListModel *model = msgListArray[indexPath.row];
    [cell initWithData:model];
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return @"删除";
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {

    if (editingStyle == UITableViewCellEditingStyleDelete) {
        [UIAlertCon_Extension alertViewDel:@"您确定要删除聊天记录吗?" type:UIAlertControllerStyleAlert controller:self delSel:^(UIAlertAction *okSel) {
            
            MessageListModel *model = self->msgListArray[indexPath.row];
            if ([YLZegoIM shared].loggedIn || [YLZegoSession shared].imUsesZego) {
                [[YLZegoIM shared] deleteConversationWithPeerUserId:model.userId - 10000];
            } else {
                [[TIMManager sharedInstance] deleteConversationAndMessages:TIM_C2C receiver:[NSString stringWithFormat:@"%ld",(long)model.userId]];
            }
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"getUnReadMsgNoti" object:nil];
            [self->msgListArray removeObject:model];
            [self.msgTableView reloadData];
        }];
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    MessageListModel *model = msgListArray[indexPath.row];
    
    //文字聊天

    [YLPushManager pushChatViewController:model.userId - 10000 otherSex:-1];
    [self.msgTableView reloadData];
    model.dataModel.unReadMsgCount = 0;
    [tableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath, nil] withRowAnimation:UITableViewRowAnimationNone];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 80;
}

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return msgListArray.count;
}

#pragma mark -
#pragma mark - Notification
- (void)receiveMessage:(NSNotification *)notification {
    msgListArray = [NSMutableArray new];
    [self getDataWithMsgList];
}

@end

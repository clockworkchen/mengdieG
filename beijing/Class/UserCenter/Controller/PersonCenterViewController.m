//
//  PersonCenterViewController.m
//  beijing
//
//  Created by yiliaogao on 2019/3/1.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "PersonCenterViewController.h"
#import "PersonCenterTableViewDatasource.h"
#import "YLNAttentionController.h"


#import "YLApplyCertificationController.h"
#import "YLSetupChargingItemsController.h"
#import "YLApplyUnionController.h"
#import "YLUnionController.h"
#import "YLSettingController.h"
#import "HelpCenterViewController.h"
#import "YLNCertifyController.h"
#import "MePhotoViewController.h"
#import "YLCertifyNowController.h"
#import "VisitorViewController.h"
#import "WatchedMeViewController.h"
#import "LockSettingViewController.h"

#import "YLTapGesture.h"
#import <TencentOpenAPI/TencentOAuth.h>
#import "NewHeaderView.h"



@interface PersonCenterViewController ()

@property (nonatomic, strong) NewHeaderView *newheaderView;

//个人数据
@property (nonatomic, strong) personalCenterHandle      *personHandle;
//公会
@property (nonatomic, strong) PersonCenterListModel     *gonghuiListModel;
@property (nonatomic, strong) PersonCenterListModel *videoSwitchModel;//视频开关
@property (nonatomic, strong) PersonCenterListModel *voiceSwitchModel;//语音开关
@property (nonatomic, strong) PersonCenterListModel *chatSwitchModel;//私信开关

//是否不是第一次加载
@property (nonatomic, assign) BOOL isNoFirstLoad;

@end

@implementation PersonCenterViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupUI];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self.navigationController setNavigationBarHidden:YES];
    
    if (_isNoFirstLoad) {
        [self getDataWithPerson];
        
        [self getDataWithAuthentication];
        
        //防止接口限制
        [self performSelector:@selector(getDataWithRedPackage) withObject:nil afterDelay:1.0];
        
        [self getDataWithAnchorAddGuild];
    }
}

#pragma mark -- UI
- (void)setupUI {
    
    self.tableViewCellSeparatorStyle = UITableViewCellSeparatorStyleNone;
    
    [self createTableView];
    
    self.baseTableView.y = 0;
    self.baseTableView.height = APP_Frame_Height;
    if (@available(iOS 11.0, *)) {
        self.baseTableView.contentInset = UIEdgeInsetsMake(0,0,SafeAreaBottomHeight,0);
    }
    [self addTableHeaderView];
    self.baseTableView.showsVerticalScrollIndicator = NO;
    self.baseTableView.bounces = NO;
    
}

- (void)addTableHeaderView {
    _newheaderView = [[NewHeaderView alloc] init];
    self.baseTableView.tableHeaderView = _newheaderView;
}

- (void)initTableDatasource {
    SLTableViewCellBlock cellBlock = ^(SLBaseTableViewCell *cell, SLBaseListModel *model) {
        [self forSubviewWithCell:cell listModel:model];
    };
    self.dataSource = [[PersonCenterTableViewDatasource alloc] initWithCellBlock:cellBlock];
    self.baseTableView.dataSource = self.dataSource;
    self.dataSource.sections = [NSMutableArray new];
    [self initTableData];
}

- (void)initTableData {

    SLTableViewSectionModel *secModel = [SLTableViewSectionModel new];
        
    NSArray *listTitleArray = @[@"视频聊天", @"语音聊天", @"私信聊天", @"未成年模式",@"收徒赚钱",@"申请公会",@"用户帮助",@"美颜设置",@"系统设置"];
    NSArray *listImageArray = @[@"", @"", @"",@"nercenter_icon_wcnms", @"newcenter_icon_stzq",@"newcenter_icon_gonghui",@"newcenter_icon_help",@"newcenter_icon_beauti",@"newcenter_icon_set"];
    for (int i = 0; i < [listTitleArray count]; i ++) {
        PersonCenterListModel *listModel = [[PersonCenterListModel alloc] init];
        listModel.title = listTitleArray[i];
        listModel.iconName = listImageArray[i];
        listModel.index = i;
        NSString *title = listTitleArray[i];
        if ([title isEqualToString:@"视频聊天"]) {
            listModel.isSwitch = YES;
            listModel.switchType = SwitchTypeVideo;
            self.videoSwitchModel = listModel;
        } else if ([title isEqualToString:@"语音聊天"]) {
            listModel.isSwitch = YES;
            listModel.switchType = SwitchTypeVoice;
            self.voiceSwitchModel = listModel;
        } else if ([title isEqualToString:@"私信聊天"]) {
            listModel.isSwitch = YES;
            listModel.switchType = SwitchTypeChat;
            self.chatSwitchModel = listModel;
        } else if ([title isEqualToString:@"申请公会"]) {
            self.gonghuiListModel = listModel;
        }
        [secModel.listModels addObject:listModel];
    }
    
    [self.dataSource.sections addObject:secModel];
    
    [self.baseTableView reloadData];
    
    _isNoFirstLoad = YES;
}

- (void)showUnionAlertView {
    [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:@"建议旗下有10名以上主播的家族长（公会）申请，否则可能你的申请无法通过审核。" alertControllerSheetActionTitles:nil alertControllerSureActionTitle:nil alertControllerCancelActionTitle:@"确定" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{

    } alertControllerAlertCancelActionBlock:^{
        YLApplyUnionController *applyUnionVC = [YLApplyUnionController new];
        applyUnionVC.title = @"创建公会";
        [self.navigationController pushViewController:applyUnionVC animated:YES];
    }];
}

#pragma mark -- Net
- (void)getDataWithPerson {
    WEAKSELF
    [YLNetworkInterface index:[YLUserDefault userDefault].t_id block:^(personalCenterHandle *handle) {
        [YLUserDefault saveRole:handle.t_role];
        [YLUserDefault saveVip:handle.t_is_vip];
        [YLUserDefault saveSvip:handle.t_is_svip];
        [YLUserDefault saveNickName:handle.nickName];
        weakSelf.personHandle = handle;
       
        [weakSelf.newheaderView setHeaderData:handle];
        //勿扰
        if (handle.t_is_not_disturb == 1) {
            //关闭
            weakSelf.videoSwitchModel.isSwitchSelected = YES;
        } else {
            //开启
            weakSelf.videoSwitchModel.isSwitchSelected = NO;
        }
        // 语音聊天
        if (handle.t_voice_switch == 1) {
            weakSelf.voiceSwitchModel.isSwitchSelected = YES;
        } else {
            weakSelf.voiceSwitchModel.isSwitchSelected = NO;
        }
        // 私信聊天
        if (handle.t_text_switch == 1) {
            weakSelf.chatSwitchModel.isSwitchSelected = YES;
        } else {
            weakSelf.chatSwitchModel.isSwitchSelected = NO;
        }
        
        //申请公会
        if (handle.isGuild == 2) {
            weakSelf.gonghuiListModel.title = @"我的公会";
        }else if(handle.isGuild == 0){
            weakSelf.gonghuiListModel.title = @"申请公会";
        }else if(handle.isGuild == 1){
            weakSelf.gonghuiListModel.title = @"我的公会(审核中)";
        }else{
            weakSelf.gonghuiListModel.title = @"我的公会(已下架)";
        }
        
        [weakSelf.baseTableView reloadData];
        
    }];
}

- (void)getDataWithAuthentication {
    WEAKSELF
    [YLNetworkInterface getUserIsIdentification:[YLUserDefault userDefault].t_id block:^(int certifyType) {
        [weakSelf.newheaderView setAnchorStatus:certifyType];
    }];
}

- (void)getDataWithRedPackage {
    [YLNetworkInterface getRedPacketCount:[YLUserDefault userDefault].t_id block:^(int total) {
        if (total > 0) {
            [YLNetworkInterface receiveRedPacket:[YLUserDefault userDefault].t_id block:^(receiveRedPacketHandle *handle) {
                [self getDataWithRedPackage];

                [self getDataWithPerson];
            }];
        }
    }];
}

- (void)getDataWithAnchorAddGuild {
    WEAKSELF
    [YLNetworkInterface getAnchorAddGuild:[YLUserDefault userDefault].t_id block:^(anchorAddGuildHandle *handle) {
        NSString *somebody = handle.t_admin_name;
        NSString *somePublic = handle.t_guild_name;
        
        if (handle != nil && ![NSString isNullOrEmpty:somebody] && ![NSString isNullOrEmpty:somePublic]) {
            
            [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:[NSString stringWithFormat:@"%@邀请您加入%@公会",somebody,somePublic] alertControllerSheetActionTitles:nil alertControllerSureActionTitle:@"接受" alertControllerCancelActionTitle:@"拒绝" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{
                [weakSelf postDataWithApplyGuild:handle.t_id isApply:1];
            } alertControllerAlertCancelActionBlock:^{
                [weakSelf postDataWithApplyGuild:handle.t_id isApply:0];
            }];
        }
    }];
}

- (void)postDataWithApplyGuild:(int)guildId isApply:(int)isApply {
    [YLNetworkInterface isApplyGuild:[YLUserDefault userDefault].t_id guildId:guildId isApply:isApply block:^(BOOL isSuccess) {
    }];
}

- (void)settingUserNotification {
    if (![SLHelper isUserNotificationEnable]) {
        [SLAlertController alertControllerWithStyle:UIAlertControllerStyleAlert controller:self alertControllerTitle:@"温馨提示" alertControllerMessage:@"请前往设置开启通知权限,您将接到更多小哥哥、小姐姐来电哟~" alertControllerSheetActionTitles:nil alertControllerSureActionTitle:@"去开启" alertControllerCancelActionTitle:@"下次再说" alertControllerSheetActionBlock:nil alertControllerAlertSureActionBlock:^{
            NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
            if([[UIApplication sharedApplication] canOpenURL:url]) {
                [NSString openScheme:UIApplicationOpenSettingsURLString];
            }
        } alertControllerAlertCancelActionBlock:nil];
    } else {
        [SVProgressHUD showInfoWithStatus:@"您已允许系统通知"];
    }
}

- (void)forSubviewWithCell:(SLBaseTableViewCell *)tableCell listModel:(SLBaseListModel *)listModel {
   PersonCenterListModel *model = (PersonCenterListModel *)listModel;
    if (model.isSwitch) {
        PersonCenterListTableViewCell *cell = (PersonCenterListTableViewCell *)tableCell;
        if (model.switchType == SwitchTypeVideo) {
            cell.switchBtn.tag = 11111;
        } else if (model.switchType == SwitchTypeVoice) {
            cell.switchBtn.tag = 22222;
        } else if (model.switchType == SwitchTypeChat) {
            cell.switchBtn.tag = 33333;
        }
        
        [cell.switchBtn addTarget:self action:@selector(clickedSwitchBtn:) forControlEvents:UIControlEventValueChanged];
    }
}

- (void)clickedSwitchBtn:(UISwitch *)sender {
    int isOn = sender.isOn;
    int type = 1;
    NSString *tip = @"";
    if (sender.tag == 11111) {
        type = 1;
        tip = @"关闭视频聊天后,您将收不到视频邀请";
    } else if (sender.tag == 22222) {
        type = 2;
        tip = @"关闭语音聊天后,您将收不到语音邀请";
    } else if (sender.tag == 33333) {
        type = 3;
        tip = @"关闭私信聊天后,您将收不到私聊消息";
    }
    [self switchButtonClick:isOn tip:tip type:type];
}

- (void)switchButtonClick:(int)isOn tip:(NSString *)tip type:(int)type{
    [SVProgressHUD show];
    [YLNetworkInterface setUpChatSwitchType:type switchType:isOn block:^(BOOL isSuccess) {
        if (isSuccess) {
            [SVProgressHUD dismiss];
            if (isOn == NO) {
                [SVProgressHUD showInfoWithStatus:tip];
            } else {
                [SVProgressHUD showSuccessWithStatus:@"设置成功"];
            }
            if (type == 1) {
                self.videoSwitchModel.isSwitchSelected = isOn;
            } else if (type == 2) {
                self.voiceSwitchModel.isSwitchSelected = isOn;
            } else if (type == 3) {
                self.chatSwitchModel.isSwitchSelected = isOn;
            }
        }
    }];
}

#pragma mark -- Delegate
- (void)clickedTableCell:(SLBaseListModel *)listModel {
    if ([listModel isKindOfClass:[PersonCenterListModel class]]) {
        PersonCenterListModel *model = (PersonCenterListModel *)listModel;
        if (!model.isSwitch) {
            switch (model.index) {
                case 3: {
                    //未成年模式
                    LockSettingViewController *vc = [[LockSettingViewController alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                }
                    break;
                case 4:{
                    //收徒
                    [YLPushManager pushInvite];
                }
                    break;
                case 5:{
                    //申请公会
                    if (_personHandle.isGuild == 0) {
                        //未申请
                        [self showUnionAlertView];
                    }else if (_personHandle.isGuild == 1){
                        //审核中
                        [SVProgressHUD showInfoWithStatus:@"您的公会正在审核中"];
                    }else if (_personHandle.isGuild == 2){
                        //已通过审核
                        YLUnionController *unionVC = [YLUnionController new];
                        [self.navigationController pushViewController:unionVC animated:YES];
                    }else{
                        //下架
                        [SVProgressHUD showInfoWithStatus:@"您的公会已下架,请联系客服!"];
                    }
                }
                    break;
                case 6: {
                    HelpCenterViewController *vc = [[HelpCenterViewController alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                }
                    break;
                case 7:{
                    //美颜设置
                    [SVProgressHUD showWithStatus:@"努力加载中..."];
                }
                    break;
                case 8:{
                    //系统设置
                    YLSettingController *settingVC = [YLSettingController new];
                    settingVC.title = @"系统设置";
                    settingVC.pcHandle = _personHandle;
                    [self.navigationController pushViewController:settingVC animated:YES];
                }
                    break;
                    
                default:
                    break;
            }
        }
    }
}

@end

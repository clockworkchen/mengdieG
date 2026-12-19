//
//  YLPushManager.m
//  beijing
//
//  Created by yiliaogao on 2019/3/5.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "YLPushManager.h"
#import "BaseView.h"
#import "UserInfoViewController.h"
//#import "NewAnchorDetailViewController.h"
#import "ServiceViewController.h"
#import "DetailViewController.h"
#import "ChatViewController.h"
#import "ServiceListViewController.h"
#import "ServiceChatViewController.h"
#import "InvitationListViewController.h"
#import "InviteViewController.h"


@implementation YLPushManager

+ (void)pushAnchorDetail:(NSInteger)anchorId {
    if (anchorId > 0) {
        UIViewController *curVC = [SLHelper getCurrentVC];
//        NewAnchorDetailViewController *anchorDetailVC = [[NewAnchorDetailViewController alloc] init];
//        anchorDetailVC.anthorId = anchorId;
//        [curVC.navigationController pushViewController:anchorDetailVC animated:YES];
        DetailViewController *anchorDetailVC = [[DetailViewController alloc] init];
        anchorDetailVC.anthorId = anchorId;
        [curVC.navigationController pushViewController:anchorDetailVC animated:YES];
    } else {
        [SVProgressHUD showInfoWithStatus:@"ID异常"];
    }
}

+ (void)pushUserInfo:(NSInteger)anchorId {
    if (anchorId > 0) {
        UIViewController *curVC = [SLHelper getCurrentVC];
        UserInfoViewController *userInfoVC = [[UserInfoViewController alloc] init];
        userInfoVC.anthorId = anchorId;
        [curVC.navigationController pushViewController:userInfoVC animated:YES];
    } else {
        [SVProgressHUD showInfoWithStatus:@"ID异常"];
    }
}

+ (void)pushFansDetail:(NSInteger)fansId {
    if (fansId > 0) {
        [self pushAnchorDetail:fansId];
    } else {
        [SVProgressHUD showInfoWithStatus:@"ID异常"];
    }
}

+ (void)bannerPushClass:(NSString *)jumpUrl {
    if ([jumpUrl hasPrefix:@"http"]) {
        //跳转到浏览器
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:jumpUrl]];
    } else {
        //跳转内部页面
        UIViewController *curVC = [SLHelper getCurrentVC];
        id classVC = [[NSClassFromString(jumpUrl) alloc] init];
        UIViewController *vc = (UIViewController *)classVC;
        [curVC.navigationController pushViewController:vc animated:YES];
    }
}

+ (void)pushChatViewController:(NSInteger)otherId otherSex:(NSInteger)sex {
    NSString *serviceids = [NSString stringWithFormat:@"%@", [[NSUserDefaults standardUserDefaults] objectForKey:@"serviceids"]];
    NSArray *ids = [serviceids componentsSeparatedByString:@","];
    if ([ids containsObject:[NSString stringWithFormat:@"%ld", otherId]] || [ids containsObject:[NSString stringWithFormat:@"%d", [YLUserDefault userDefault].t_id]]) {
        [self pushServiceChatViewController:otherId];
    } else {
        if ([YLUserDefault userDefault].t_sex == 0 && [YLUserDefault userDefault].t_role == 0) {
            [SVProgressHUD showInfoWithStatus:@"认证主播才能给用户发消息"];
            return;
        }
        if (sex == [YLUserDefault userDefault].t_sex) {
            [SVProgressHUD showInfoWithStatus:@"暂未开放同性用户交流"];
        } else {
            [self pushChatViewController:otherId];
        }
    }
}

+ (void)pushChatViewController:(NSInteger)otherId {
    UIViewController *curVC = [SLHelper getCurrentVC];
    ChatViewController *chatVC = [[ChatViewController alloc] init];
    chatVC.otherUserId = otherId;
    [curVC.navigationController pushViewController:chatVC animated:YES];
}

+ (void)pushServiceChatViewController:(NSInteger)otherId {
    UIViewController *curVC = [SLHelper getCurrentVC];
    ServiceChatViewController *chatVC = [[ServiceChatViewController alloc] init];
    chatVC.otherUserId = otherId;
    [curVC.navigationController pushViewController:chatVC animated:YES];
}

+ (void)pushService {
    UIViewController *curVC = [SLHelper getCurrentVC];
    ServiceListViewController *listVC = [[ServiceListViewController alloc] init];
    [curVC.navigationController pushViewController:listVC animated:YES];
}

//+ (void)pushService {
//    NSString *path = [YLUserDefault userDefault].qqCustomer;
//    if (path == nil) {
//        [SVProgressHUD showInfoWithStatus:@"客服信息错误，请联系管理员查看"];
//        return;
//    }
//    if ([path hasPrefix:@"http"]) {
//        // 53
//        ServiceViewController *vc = [[ServiceViewController alloc] init];
//        vc.navTitle = @"联系客服";
//        vc.urlStr = path;
//        UIViewController *nowVC = [SLHelper getCurrentVC];
//        [nowVC.navigationController pushViewController:vc animated:YES];
//    } else {
//        // QQ
//        if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"mqq://"]]) {
//            NSString *openQQUrl = [NSString stringWithFormat:@"mqq://im/chat?chat_type=wpa&uin=%@&version=1&src_type=web",[YLUserDefault userDefault].qqCustomer];
//            NSURL *url = [NSURL URLWithString:openQQUrl];
//            [[UIApplication sharedApplication] openURL:url];
//        } else {
//            [SVProgressHUD showInfoWithStatus:@"您的手机未安装QQ"];
//        }
//    }
//}

+ (void)pushInvite {
    UIViewController *nowVC = [SLHelper getCurrentVC];
    InviteViewController *vc = [[InviteViewController alloc] init];
    [nowVC.navigationController pushViewController:vc animated:YES];
}



@end

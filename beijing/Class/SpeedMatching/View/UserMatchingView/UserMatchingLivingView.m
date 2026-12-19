//
//  UserMatchingLivingView.m
//  beijing
//
//  Created by yiliaogao on 2019/2/20.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "UserMatchingLivingView.h"

@implementation UserMatchingLivingView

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
    
    [self addSubview:self.fullVideoImageView];
    
    [self addSubview:self.fullVideoBlackView];
    
    [self addSubview:self.userMatchingLivingPersonView];

    [self addSubview:self.anchorMatchingLivingPersonView];
    
    [self addSubview:self.smallRightTopVideoImageView];
    
    [self addSubview:self.smallRightTopVideoBlackView];
    
    [self addSubview:self.userMatchingLivingActionView];
    
    [self addSubview:self.msgListVC.view];
    
    [self addSubview:self.chatLivingTextView];
}

- (void)setAnchorModel:(UserMatchingAnchorModel *)anchorModel {
    _anchorModel = anchorModel;
    [_userMatchingLivingPersonView initWithData:_anchorModel];
}

- (void)setPersonHandle:(PersonalDataHandle *)personHandle {
    _personHandle = personHandle;
    [_anchorMatchingLivingPersonView initWithData:_personHandle];
}

- (void)setIsUserMatching:(BOOL)isUserMatching {
    _isUserMatching = isUserMatching;
    _userMatchingLivingPersonView.hidden = !_isUserMatching;
    _anchorMatchingLivingPersonView.hidden = _isUserMatching;
    _userMatchingLivingActionView.isUserMatching = _isUserMatching;
}

- (void)chatLivingMsgListData:(NSString *)content isSelf:(BOOL)isSelf isSystemMsg:(BOOL)isSystemMsg {
    NSMutableArray *list = [NSMutableArray new];
    ChatLivingMsgListModel *model = [[ChatLivingMsgListModel alloc] init];
    model.content = content;
    model.isSelf  = isSelf;
    model.isSystemMsg = isSystemMsg;
    [list addObject:model];
    _msgListVC.listArray = list;
}

- (ChatLivingMsgListViewController *)msgListVC {
    if (!_msgListVC) {
        _msgListVC = [[ChatLivingMsgListViewController alloc] init];
        _msgListVC.view.frame = CGRectMake(15, APP_Frame_Height-380, App_Frame_Width-30, 180);
    }
    return _msgListVC;
}

- (UserMatchingLivingPersonView *)userMatchingLivingPersonView {
    if (!_userMatchingLivingPersonView) {
        _userMatchingLivingPersonView = [[UserMatchingLivingPersonView alloc] initWithFrame:CGRectMake(0, SafeAreaTopHeight-44, App_Frame_Width, 60)];
    }
    return _userMatchingLivingPersonView;
}

- (AnchorMatchingLivingPersonView *)anchorMatchingLivingPersonView {
    if (!_anchorMatchingLivingPersonView) {
        _anchorMatchingLivingPersonView = [[AnchorMatchingLivingPersonView alloc] initWithFrame:CGRectMake(0, SafeAreaTopHeight-44, App_Frame_Width, 60)];
    }
    return _anchorMatchingLivingPersonView;
}

- (UserMatchingLivingActionView *)userMatchingLivingActionView {
    if (!_userMatchingLivingActionView) {
        _userMatchingLivingActionView = [[UserMatchingLivingActionView alloc] initWithFrame:CGRectMake(0, APP_Frame_Height-140, App_Frame_Width, 140)];
    }
    return _userMatchingLivingActionView;
}

- (UIImageView *)fullVideoImageView {
    if (!_fullVideoImageView) {
        _fullVideoImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
        _fullVideoImageView.contentMode = UIViewContentModeScaleAspectFill;
        _fullVideoImageView.clipsToBounds = YES;
    }
    return _fullVideoImageView;
}

- (UIView *)fullVideoBlackView {
    if (!_fullVideoBlackView) {
        _fullVideoBlackView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, App_Frame_Width, APP_Frame_Height)];
        _fullVideoBlackView.backgroundColor = [UIColor clearColor];
    }
    return _fullVideoBlackView;
}

- (UIImageView *)smallRightTopVideoImageView {
    if (!_smallRightTopVideoImageView) {
        _smallRightTopVideoImageView = [[UIImageView alloc] initWithFrame:CGRectMake(App_Frame_Width-100, SafeAreaTopHeight-44, 90, 172)];
        _smallRightTopVideoImageView.contentMode = UIViewContentModeScaleAspectFill;
        _smallRightTopVideoImageView.clipsToBounds = YES;
    }
    return _smallRightTopVideoImageView;
}

- (UIView *)smallRightTopVideoBlackView {
    if (!_smallRightTopVideoBlackView) {
        _smallRightTopVideoBlackView = [[UIView alloc] initWithFrame:CGRectMake(App_Frame_Width-100, SafeAreaTopHeight-44, 90, 172)];
        _smallRightTopVideoBlackView.backgroundColor = [UIColor clearColor];
    }
    return _smallRightTopVideoBlackView;
}

- (ChatLivingTextView *)chatLivingTextView {
    if (!_chatLivingTextView) {
        _chatLivingTextView = [[ChatLivingTextView alloc] initWithFrame:CGRectMake(0, self.height, App_Frame_Width, 50)];
    }
    return _chatLivingTextView;
}

@end

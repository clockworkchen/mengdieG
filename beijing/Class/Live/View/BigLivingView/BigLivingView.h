//
//  BigLivingView.h
//  beijing
//
//  Created by yiliaogao on 2019/4/22.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseView.h"
#import "ChatLivingTextView.h"
#import "BigLivingMsgListViewController.h"

NS_ASSUME_NONNULL_BEGIN

@protocol BigLivingViewDelegate <NSObject>

- (void)didSelectBigLivingViewWithBtn:(NSInteger)btnTag;

@end

@interface BigLivingView : BaseView

@property (nonatomic, strong) BigLivingMsgListViewController   *msgListVC;

@property (nonatomic, strong) ChatLivingTextView *livingTextView;

@property (nonatomic, strong) UIImageView *iconImageView;

@property (nonatomic, strong) UILabel     *nickNameLb;

@property (nonatomic, strong) UILabel     *fansNumberLb;

@property (nonatomic, strong) UIButton    *userCountBtn;

@property (nonatomic, strong) UIButton    *fansBtn;

@property (nonatomic, strong) UIButton    *giftBtn;

@property (nonatomic, strong) UIButton    *changeBtn;

@property (nonatomic, assign) BOOL        isAnthor;

@property (nonatomic, weak) id<BigLivingViewDelegate> delegate;

- (void)initWithData:(NSDictionary *)dic;

- (void)bigLivingMsgListData:(BigLivingMsgListModel *)model;

@end

NS_ASSUME_NONNULL_END

//
//  VoiceViewController.h
//  beijing
//
//  Created by 黎 涛 on 2019/9/20.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "BaseViewController.h"
#import "VoiceManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface VoiceViewController : BaseViewController

@property (nonatomic, strong) NSDictionary *userInfo;
@property (nonatomic, assign) NSInteger otherId; 
@property (nonatomic, assign) VoiceType voiceType;
@property (nonatomic, assign) int    roomId;

@property (nonatomic, assign) BOOL isJiedan; //是否接单跳过来的接视频   逻辑须修改。
@property (nonatomic, assign) int chatType;

@end

NS_ASSUME_NONNULL_END

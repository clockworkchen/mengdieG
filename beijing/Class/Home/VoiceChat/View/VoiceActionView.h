//
//  VoiceActionView.h
//  beijing
//
//  Created by 刘森林 on 2020/3/19.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "BaseView.h"

@protocol VoiceActionViewDelegate <NSObject>

- (void)didSelectVoiceActionViewWithBtn:(NSInteger)tag;

@end

NS_ASSUME_NONNULL_BEGIN

@interface VoiceActionView : BaseView

@property (nonatomic, strong) UIButton  *muteBtn;

@property (nonatomic, strong) UIButton  *voiceBtn;

@property (nonatomic, strong) UIButton  *followBtn;

@property (nonatomic, weak) id<VoiceActionViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END

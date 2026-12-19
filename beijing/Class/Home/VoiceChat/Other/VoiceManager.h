//
//  VoiceManager.h
//  beijing
//
//  Created by 黎 涛 on 2019/9/20.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum
{
    VoiceTypeCallOther = 1,  //呼叫其他人
    VoiceTypeNewVoice,       //新语音来电
    VoiceTypeConnect,        //接通
}VoiceType;

NS_ASSUME_NONNULL_BEGIN

@interface VoiceManager : NSObject

@property (nonatomic, assign) VoiceType voiceType;
@property (nonatomic, assign) NSInteger otherId;   //对方的id
@property (nonatomic, assign) NSInteger userId;    //用户的id
@property (nonatomic, assign) NSInteger anchorId;  //主播的id
@property (nonatomic, assign) BOOL isUser;
@property (nonatomic, assign) int  roomId;
@property (nonatomic, copy) NSString *userSig;

@property (nonatomic, assign) BOOL isJiedan; //是否接单跳过来的接视频   逻辑须修改。
@property (nonatomic, assign) int chatType;

+ (instancetype)shareManager;

- (void)callOtherWithOtherId:(NSInteger)otherId isJiedan:(BOOL)isJiedan chatType:(int)chatType;

- (void)newVoiceComeWithOtherId:(NSInteger)otherId roomId:(int)roomId;

- (void)hangupVoiceWithOtherId:(NSInteger)otherId;

- (void)receiveHangupMessage;

@end

NS_ASSUME_NONNULL_END

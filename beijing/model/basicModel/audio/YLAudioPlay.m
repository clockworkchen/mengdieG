//
//  YLAudioPlay.m
//  wavDemo
//
//  Created by zhou last on 2018/7/27.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLAudioPlay.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import "YLUserDefault.h"

@interface YLAudioPlay ()
{
    dispatch_source_t timer;
}

@property (nonatomic ,strong) AVAudioPlayer *audioPlay;
@property (nonatomic ,strong) AVAudioPlayer *backAudioPlay;
@property (nonatomic ,strong) CADisplayLink *displayLink;

@property (nonatomic, strong) AVAudioPlayer *noVoiceAudioPlayer;
@property (nonatomic, strong) dispatch_queue_t audioQueue;
@property (atomic, assign) BOOL ringing;


@end

@implementation YLAudioPlay

#pragma mark ---- 实例
+ (id)shareInstance
{
    static YLAudioPlay *audioPlay = nil;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (!audioPlay) {
            audioPlay = [YLAudioPlay new];
        }
    });
    
    return audioPlay;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _audioQueue = dispatch_queue_create("com.ailianmake.chat.ringtone", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (BOOL)audioInputAvailable
{
    return [[AVAudioSession sharedInstance] isInputAvailable];
}

- (void)playNamed:(NSString *)name type:(NSString *)type loops:(NSInteger)loops volume:(float)volume
{
    dispatch_async(self.audioQueue, ^{
        if (![self audioInputAvailable]) {
            return;
        }
        [self.audioPlay stop];
        NSString *soundPath = [[NSBundle mainBundle] pathForResource:name ofType:type];
        if (soundPath.length == 0) {
            self.ringing = NO;
            return;
        }
        AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:soundPath] error:nil];
        player.volume = volume;
        player.numberOfLoops = loops;
        player.currentTime = 0;
        self.audioPlay = player;
        self.ringing = [player play];
    });
}

- (void)stopRinging
{
    dispatch_async(self.audioQueue, ^{
        [self.audioPlay stop];
        self.audioPlay.currentTime = 0;
        self.ringing = NO;
    });
}


- (void)callPlay
{
    NSString *isJiedan = [[NSUserDefaults standardUserDefaults] objectForKey:@"ISJIEDAN"];
    if (isJiedan.length > 0 && [isJiedan isEqualToString:@"YES"]) {
        [self playNamed:@"autoCallBGM" type:@"mp3" loops:-1 volume:1];
    } else {
        [self playNamed:@"call" type:@"wav" loops:-1 volume:1];
    }
}

- (void)callMSGPlay {
    //如果正在聊天就不播放消息提示音
    if ([YLUserDefault userDefault].connectOnLine) {
        return;
    }
    dispatch_async(self.audioQueue, ^{
        if (![self audioInputAvailable]) {
            return;
        }
        NSString *soundPath = [[NSBundle mainBundle] pathForResource:@"msg" ofType:@"wav"];
        if (soundPath.length == 0) {
            return;
        }
        self.backAudioPlay = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:soundPath] error:nil];
        self.backAudioPlay.volume = 1;
        self.backAudioPlay.numberOfLoops = 0;
        self.backAudioPlay.currentTime = 0;
        [self.backAudioPlay play];
    });
}

- (void)callMSGEndPlay
{
    dispatch_async(self.audioQueue, ^{
        if (![self audioInputAvailable]) {
            return;
        }
        [self.backAudioPlay stop];
        self.backAudioPlay.currentTime = 0;
    });
}



- (void)callEndPlay
{
    [self stopRinging];
    [self cancelPlay];
}

- (void)callEndNoSoundsPaly {
    NSString *isJiedan = [[NSUserDefaults standardUserDefaults] objectForKey:@"ISJIEDAN"];
    if (isJiedan.length > 0 && [isJiedan isEqualToString:@"YES"]) {
        return;
    }
    [self stopRinging];
}

- (void)anchorMatchingCallPlay {
    [self stopRinging];
    [self matchingPlay];
}

- (void)matchingPlay {
    [self playNamed:@"matching" type:@"wav" loops:0 volume:0.8];
}

- (int)playTime
{
    return self.ringing ? 1 : 0;
}


- (void)cancelPlay
{
    [self playNamed:@"cancel" type:@"wav" loops:0 volume:0.8];
}


#pragma mark ---- 开始震动
- (void)startAlertSound
{
    dispatch_queue_t  queue = dispatch_get_global_queue(0, 0);
    
    // 创建一个 timer 类型定时器 （ DISPATCH_SOURCE_TYPE_TIMER）
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    
    //设置定时器的各种属性（何时开始，间隔多久执行）
    // GCD 的时间参数一般为纳秒 （1 秒 = 10 的 9 次方 纳秒）
    // 指定定时器开始的时间和间隔的时间
    dispatch_source_set_timer(timer, DISPATCH_TIME_NOW, 2.5 * NSEC_PER_SEC, 0);
    
    // 任务回调
    dispatch_source_set_event_handler(timer, ^{
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
    });
    
    // 开始定时器任务（定时器默认开始是暂停的，需要复位开启）
    dispatch_resume(timer);
}

#pragma mark ---- 结束震动
-(void)stopDisplayLink{
    NSString *isJiedan = [[NSUserDefaults standardUserDefaults] objectForKey:@"ISJIEDAN"];
    if (isJiedan.length > 0 && [isJiedan isEqualToString:@"YES"]) {
        return;
    }
    if (timer) {
        dispatch_source_cancel(timer);
        timer = nil;
    }
}


//播放无声音乐
- (void)startPlayNoVoiceMP3 {
    dispatch_async(self.audioQueue, ^{
        [self.noVoiceAudioPlayer stop];
        AVAudioSession *audioSession = [AVAudioSession sharedInstance];
        [audioSession setCategory:AVAudioSessionCategoryPlayback withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];
        [audioSession setActive:YES error:nil];
        if (![audioSession isInputAvailable]) {
            return;
        }
        NSString *soundPath = [[NSBundle mainBundle] pathForResource:@"0000" ofType:@"mp3"];
        if (soundPath.length == 0) {
            return;
        }
        self.noVoiceAudioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:soundPath] error:nil];
        self.noVoiceAudioPlayer.numberOfLoops = -1;
        [self.noVoiceAudioPlayer play];
    });
}

- (void)stopPlayNoVoiceMP3 {
    dispatch_async(self.audioQueue, ^{
        [self.noVoiceAudioPlayer stop];
        self.noVoiceAudioPlayer = nil;
    });
}


@end

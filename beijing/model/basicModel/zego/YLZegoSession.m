#import "YLZegoSession.h"
#import "APIManager.h"
#import "DefineConstants.h"
#import "YLUserDefault.h"
#import <time.h>

@interface YLZegoSession ()
@property (nonatomic, assign, readwrite) BOOL imUsesZego;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSString *> *providers;
@property (nonatomic, assign) NSInteger waitGeneration;
@property (nonatomic, assign) BOOL capabilityRunning;
@property (nonatomic, assign) int clockRoom;
@property (nonatomic, assign) NSTimeInterval clockBase;
// 以下只在主线程访问
@property (nonatomic, strong) NSMutableSet<NSString *> *hangupsInFlight;
@property (nonatomic, assign) NSInteger hangupFailures;
@end

@implementation YLZegoSession

+ (instancetype)shared {
    static YLZegoSession *session;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        session = [YLZegoSession new];
        session.providers = [NSMutableDictionary dictionary];
        session.hangupsInFlight = [NSMutableSet set];
    });
    return session;
}

- (NSString *)url:(NSString *)path {
    return [NSString stringWithFormat:@"%@%@", INTERFACEADDRESS, path];
}

- (NSDictionary *)objectFrom:(id)dataBody {
    id object = dataBody[@"m_object"];
    if ([object isKindOfClass:[NSDictionary class]]) {
        return object;
    }
    if ([object isKindOfClass:[NSString class]]) {
        NSData *data = [(NSString *)object dataUsingEncoding:NSUTF8StringEncoding];
        id parsed = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if ([parsed isKindOfClass:[NSDictionary class]]) {
            return parsed;
        }
    }
    return nil;
}

- (void)refreshIMConfig:(void (^)(BOOL))done {
    int uid = [YLUserDefault userDefault].t_id;
    if (uid <= 0) {
        if (done) done(NO);
        return;
    }
    [APIManager requestWithChatPath:[self url:@"/app/getImConfig.html"] Param:@{@"userId": @(uid)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        NSDictionary *object = [self objectFrom:dataBody];
        BOOL zego = code == 1 && [object[@"provider"] isEqualToString:@"zego"];
        self.imUsesZego = zego;
        if (done) done(zego);
    } failed:^(NSString *error) {
        if (done) done(NO);
    }];
}

- (void)reportCapability:(int)version {
    int uid = [YLUserDefault userDefault].t_id;
    if (uid <= 0) {
        return;
    }
    [APIManager requestWithChatPath:[self url:@"/app/rtcCapability.html"] Param:@{@"userId": @(uid), @"rtcVersion": @(version)} success:^(id dataBody) {
        NSLog(@"rtcCapability v=%d status=%@", version, dataBody[@"m_istatus"]);
    } failed:^(NSString *error) {
        NSLog(@"rtcCapability failed");
    }];
}

- (void)capabilityTick {
    if (!self.capabilityRunning) {
        return;
    }
    [self reportCapability:1];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self capabilityTick];
    });
}

- (void)startCapabilityReports {
    if (self.capabilityRunning) {
        return;
    }
    self.capabilityRunning = YES;
    [self capabilityTick];
}

- (void)stopCapabilityReports {
    if (!self.capabilityRunning) {
        return;
    }
    self.capabilityRunning = NO;
    [self reportCapability:0];
}

- (void)rememberRoom:(int)roomId provider:(NSString *)provider peerId:(int)peerId chatType:(int)chatType {
    if (roomId <= 0) {
        return;
    }
    self.providers[@(roomId)] = provider.length ? provider : @"agora";
    self.activeRoomId = roomId;
    self.activePeerId = peerId;
    self.activeChatType = chatType;
    self.activeProvider = self.providers[@(roomId)];
}

- (BOOL)hasProviderForRoom:(int)roomId {
    return [self.providers[@(roomId)] length] > 0;
}

- (void)resolveRoom:(int)roomId peerId:(int)peerId chatType:(int)chatType done:(void (^)(BOOL, BOOL))done {
    if ([self hasProviderForRoom:roomId]) {
        if (done) done(YES, [self roomUsesZego:roomId]);
        return;
    }
    [self queryRoomState:roomId done:^(NSDictionary *state) {
        NSString *provider = [NSString stringWithFormat:@"%@", state[@"provider"] ?: @""];
        if (state == nil || provider.length == 0 || [provider isEqualToString:@"(null)"]) {
            if (done) done(NO, NO);
            return;
        }
        int resolvedChatType = chatType;
        if (state[@"chatType"]) {
            resolvedChatType = [state[@"chatType"] intValue];
        }
        [self rememberRoom:roomId provider:provider peerId:peerId chatType:resolvedChatType];
        NSLog(@"rtc room %d provider=%@", roomId, provider);
        if (done) done(YES, [provider isEqualToString:@"zego"]);
    }];
}

- (BOOL)roomUsesZego:(int)roomId {
    NSString *provider = self.providers[@(roomId)] ?: self.activeProvider;
    return [provider isEqualToString:@"zego"];
}

- (void)queryRoomState:(int)roomId done:(void (^)(NSDictionary * _Nullable))done {
    int uid = [YLUserDefault userDefault].t_id;
    [APIManager requestWithChatPath:[self url:@"/app/rtcRoomState.html"] Param:@{@"userId": @(uid), @"roomId": @(roomId)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        done(code == 1 ? [self objectFrom:dataBody] : nil);
    } failed:^(NSString *error) {
        done(nil);
    }];
}

- (void)fetchRoomSign:(int)roomId done:(void (^)(NSDictionary * _Nullable))done {
    [self fetchRoomSign:roomId result:^(NSDictionary *sign, NSString *message) {
        if (done) done(sign);
    }];
}

- (void)fetchRoomSign:(int)roomId result:(void (^)(NSDictionary * _Nullable, NSString * _Nullable))done {
    int uid = [YLUserDefault userDefault].t_id;
    [APIManager requestWithChatPath:[self url:@"/app/getZegoRoomSign.html"] Param:@{@"userId": @(uid), @"roomId": @(roomId)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        NSString *message = [NSString stringWithFormat:@"%@", dataBody[@"m_strMessage"] ?: @""];
        if (code == 1) {
            if (done) done([self objectFrom:dataBody], nil);
            return;
        }
        if (done) done(nil, message.length && ![message isEqualToString:@"(null)"] ? message : @"ZEGO 取签失败");
    } failed:^(NSString *error) {
        if (done) done(nil, @"ZEGO 取签失败");
    }];
}

- (void)queryMansionRoomState:(int)mansionRoomId done:(void (^)(NSDictionary * _Nullable))done {
    int uid = [YLUserDefault userDefault].t_id;
    [APIManager requestWithChatPath:[self url:@"/app/rtcRoomState.html"] Param:@{@"userId": @(uid), @"mansionRoomId": @(mansionRoomId)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        done(code == 1 ? [self objectFrom:dataBody] : nil);
    } failed:^(NSString *error) {
        done(nil);
    }];
}

- (void)fetchMansionRoomSign:(int)mansionRoomId result:(void (^)(NSDictionary * _Nullable, NSString * _Nullable))done {
    int uid = [YLUserDefault userDefault].t_id;
    [APIManager requestWithChatPath:[self url:@"/app/getZegoRoomSign.html"] Param:@{@"userId": @(uid), @"mansionRoomId": @(mansionRoomId)} success:^(id dataBody) {
        int code = [[NSString stringWithFormat:@"%@", dataBody[@"m_istatus"]] intValue];
        NSString *message = [NSString stringWithFormat:@"%@", dataBody[@"m_strMessage"] ?: @""];
        if (code == 1) {
            if (done) done([self objectFrom:dataBody], nil);
            return;
        }
        if (done) done(nil, message.length && ![message isEqualToString:@"(null)"] ? message : @"ZEGO 取签失败");
    } failed:^(NSString *error) {
        if (done) done(nil, @"ZEGO 取签失败");
    }];
}

- (void)waitUntilMansionReady:(int)mansionRoomId timeout:(BOOL)timeout done:(void (^)(BOOL, NSString * _Nullable))done {
    NSInteger generation = ++self.waitGeneration;
    [self pollMansionRoom:mansionRoomId generation:generation attempt:0 timeout:timeout done:done];
}

- (void)pollMansionRoom:(int)mansionRoomId generation:(NSInteger)generation attempt:(int)attempt timeout:(BOOL)timeout done:(void (^)(BOOL, NSString * _Nullable))done {
    if (generation != self.waitGeneration) {
        return;
    }
    if (timeout && attempt > 40) {
        done(NO, @"等待接通超时");
        return;
    }
    [self queryMansionRoomState:mansionRoomId done:^(NSDictionary *state) {
        if (generation != self.waitGeneration) {
            return;
        }
        NSString *phase = [NSString stringWithFormat:@"%@", state[@"state"] ?: @""];
        NSLog(@"mansion rtc state room=%d state=%@", mansionRoomId, phase);
        if ([phase isEqualToString:@"ready"]) {
            done(YES, nil);
            return;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self pollMansionRoom:mansionRoomId generation:generation attempt:attempt + 1 timeout:timeout done:done];
        });
    }];
}

- (void)fetchToken:(int)roomId mansionRoomId:(int)mansionRoomId done:(void (^)(NSString * _Nullable))done {
    NSMutableDictionary *param = [@{@"userId": @([YLUserDefault userDefault].t_id)} mutableCopy];
    param[mansionRoomId > 0 ? @"mansionRoomId" : @"roomId"] = @(mansionRoomId > 0 ? mansionRoomId : roomId);
    [APIManager requestSilentWithChatPath:[self url:@"/app/getZegoRoomSign.html"] Param:param done:^(NSDictionary *body) {
        id token = [self statusOf:body] == 1 ? [self objectFrom:body][@"rtcToken"] : nil;
        done([token isKindOfClass:[NSString class]] && [token length] ? token : nil);
    }];
}

- (int)statusOf:(NSDictionary *)body {
    return [[NSString stringWithFormat:@"%@", body[@"m_istatus"]] intValue];
}

#pragma mark - 通话计时

- (NSTimeInterval)now {
    return clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) / (double)NSEC_PER_SEC;
}

- (void)startClock:(int)roomId {
    if (roomId > 0 && self.clockRoom != roomId) {
        self.clockRoom = roomId;
        self.clockBase = [self now];
    }
}

- (NSInteger)elapsedForRoom:(int)roomId {
    return roomId > 0 && roomId == self.clockRoom ? (NSInteger)([self now] - self.clockBase) : -1;
}

// ponytail: 没用 paidSeconds，余额耗尽由服务端判定并推送；要做本地倒计时提醒时再取。
- (void)syncClock:(int)roomId {
    [self fetchElapsed:roomId done:^(NSInteger elapsed) {
        NSTimeInterval base = [self now] - elapsed;
        if (self.clockRoom == roomId && fabs(base - self.clockBase) >= 2) {
            self.clockBase = base;
        }
    }];
}

- (void)fetchElapsed:(int)roomId done:(void (^)(NSInteger elapsed))done {
    if (roomId <= 0) {
        return;
    }
    NSDictionary *param = @{@"userId": @([YLUserDefault userDefault].t_id), @"roomId": @(roomId)};
    [APIManager requestSilentWithChatPath:[self url:@"/app/getCallTiming.html"] Param:param done:^(NSDictionary *body) {
        id elapsed = [self statusOf:body] == 1 ? [self objectFrom:body][@"elapsedSeconds"] : nil;
        if ([elapsed respondsToSelector:@selector(integerValue)]) {
            done([elapsed integerValue]);
        }
    }];
}

#pragma mark - 挂断必达

// 键 uid:mansionRoomId:roomId，值 {elapsed: 已通话秒数(-1 未知), at: 挂断时刻}
static NSString * const kPendingHangups = @"pending_hangup";

- (NSDictionary *)pendingHangups {
    return [[NSUserDefaults standardUserDefaults] dictionaryForKey:kPendingHangups] ?: @{};
}

- (void)storeHangup:(NSString *)key value:(NSDictionary *)value {
    NSMutableDictionary *pending = [[self pendingHangups] mutableCopy];
    pending[key] = value;
    [[NSUserDefaults standardUserDefaults] setObject:pending forKey:kPendingHangups];
    [[NSUserDefaults standardUserDefaults] synchronize]; // 挂断后进程可能立刻被杀
}

- (void)submitHangup:(int)roomId mansionRoomId:(int)mansionRoomId done:(void (^)(void))done {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self submitHangup:roomId mansionRoomId:mansionRoomId done:done];
        });
        return;
    }
    int uid = [YLUserDefault userDefault].t_id;
    if (uid <= 0 || (roomId <= 0 && mansionRoomId <= 0)) {
        if (done) done();
        return;
    }
    NSString *key = [NSString stringWithFormat:@"%d:%d:%d", uid, mansionRoomId, roomId];
    // 首个挂断时刻为准；已有记录说明这次晚于实际挂断，按重试处理
    BOOL late = [self pendingHangups][key] != nil;
    if (!late) {
        [self storeHangup:key value:@{@"elapsed": @([self elapsedForRoom:roomId]), @"at": @([[NSDate date] timeIntervalSince1970])}];
    }
    self.hangupFailures = 0;
    [self sendHangup:key retry:late done:done];
}

- (void)flushHangups {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(flushHangups) object:nil];
    for (NSString *key in [self pendingHangups].allKeys) {
        [self sendHangup:key retry:YES done:nil];
    }
}

- (void)sendHangup:(NSString *)key retry:(BOOL)retry done:(void (^)(void))done {
    NSDictionary *value = [self pendingHangups][key];
    NSArray<NSString *> *ids = [key componentsSeparatedByString:@":"];
    // 属于另一个账号的等该账号登录后再发
    BOOL mine = ids.count == 3 && ids[0].intValue == [YLUserDefault userDefault].t_id;
    // 服务端 40 秒离线宽限早已结束，超过一天的记录没有意义
    BOOL expired = value && [[NSDate date] timeIntervalSince1970] - [value[@"at"] doubleValue] > 24 * 3600;
    if (expired) {
        [self storeHangup:key value:nil];
    }
    if (!value || !mine || expired || [self.hangupsInFlight containsObject:key]) {
        if (done) done();
        return;
    }
    [self.hangupsInFlight addObject:key];
    int mansionRoomId = ids[1].intValue;
    int roomId = ids[2].intValue;
    NSMutableDictionary *param = [@{@"userId": @(ids[0].intValue)} mutableCopy];
    if (roomId > 0) {
        param[@"roomId"] = @(roomId);
    }
    if (mansionRoomId > 0) {
        param[@"mansionRoomId"] = @(mansionRoomId);
        param[@"breakUserId"] = param[@"userId"];
    }
    if (retry) {
        param[@"retry"] = @YES;
        param[@"elapsedSeconds"] = value[@"elapsed"];
    }
    NSString *path = mansionRoomId == 0 ? @"/app/breakLink.html" : roomId == 0 ? @"/app/closeMansionLink.html" : @"/app/breakMansionLink.html";
    [APIManager requestSilentWithChatPath:[self url:path] Param:param done:^(NSDictionary *body) {
        int status = [self statusOf:body];
        NSLog(@"hangup %@ retry=%d status=%d msg=%@", key, retry, status, body[@"m_strMessage"]);
        [self.hangupsInFlight removeObject:key];
        // -5：房间已结束或本人不在房内，重试也不会变
        if (status == 1 || status == -5) {
            [self storeHangup:key value:nil];
        } else {
            // 所有待发共用一个定时器，避免每条各自叠加重试链
            self.hangupFailures += 1;
            NSTimeInterval delay = MIN(30, pow(2, MIN(self.hangupFailures, 5)));
            [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(flushHangups) object:nil];
            [self performSelector:@selector(flushHangups) withObject:nil afterDelay:delay];
        }
        if (done) done();
    }];
}

- (void)cancelWait {
    self.waitGeneration += 1;
}

- (void)waitUntilReady:(int)roomId done:(void (^)(BOOL, NSString * _Nullable))done {
    NSInteger generation = ++self.waitGeneration;
    [self pollRoom:roomId generation:generation attempt:0 done:done];
}

- (void)pollRoom:(int)roomId generation:(NSInteger)generation attempt:(int)attempt done:(void (^)(BOOL, NSString * _Nullable))done {
    if (generation != self.waitGeneration) {
        return;
    }
    if (attempt > 40) {
        done(NO, @"等待接通超时");
        return;
    }
    [self queryRoomState:roomId done:^(NSDictionary *state) {
        if (generation != self.waitGeneration) {
            return;
        }
        NSString *phase = [NSString stringWithFormat:@"%@", state[@"state"] ?: @""];
        NSString *provider = [NSString stringWithFormat:@"%@", state[@"provider"] ?: @""];
        if (provider.length) {
            self.providers[@(roomId)] = provider;
            self.activeProvider = provider;
        }
        if ([phase isEqualToString:@"ready"]) {
            done(YES, nil);
            return;
        }
        if ([phase isEqualToString:@"closed"]) {
            done(NO, @"房间已关闭");
            return;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self pollRoom:roomId generation:generation attempt:attempt + 1 done:done];
        });
    }];
}

@end

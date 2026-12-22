#import "YLZegoSession.h"
#import "APIManager.h"
#import "DefineConstants.h"
#import "YLUserDefault.h"

@interface YLZegoSession ()
@property (nonatomic, assign, readwrite) BOOL imUsesZego;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSString *> *providers;
@property (nonatomic, assign) NSInteger waitGeneration;
@property (nonatomic, assign) BOOL capabilityRunning;
@end

@implementation YLZegoSession

+ (instancetype)shared {
    static YLZegoSession *session;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        session = [YLZegoSession new];
        session.providers = [NSMutableDictionary dictionary];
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

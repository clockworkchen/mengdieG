//
//  YLUserDefault.m
//  beijing
//
//  Created by zhou last on 2018/7/2.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLUserDefault.h"
#import "NSString+Extension.h"

@implementation YLUserDefault

+ (YLUserDefault *)userDefault
{
    YLUserDefault *userD = [YLUserDefault new];
    
    return userD;
}

//保存用户信息
+ (void)saveUserDefault:(NSString *)gold t_id:(NSString *)t_id t_is_vip:(NSString *)t_is_vip t_role:(NSString *)t_role
{
    [[NSUserDefaults standardUserDefaults] setObject:gold forKey:@"gold"];
    [[NSUserDefaults standardUserDefaults] setObject:t_id forKey:@"t_id"];
//    [[NSUserDefaults standardUserDefaults] setObject:t_role forKey:@"t_role"];

    if (![NSString isNullOrEmpty:t_is_vip]) {
        [[NSUserDefaults standardUserDefaults] setObject:t_is_vip forKey:@"t_is_vip"];
    }else{
        [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithInt:1] forKey:@"t_is_vip"];
    }
    
    if ([t_role intValue] == 1) {
        [[NSUserDefaults standardUserDefaults] setObject:@"1" forKey:@"t_role"];
    }else{
        [[NSUserDefaults standardUserDefaults] setObject:@"0" forKey:@"t_role"];
    }
}

+ (void)saveNickName:(NSString *)nickName {
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%@", nickName] forKey:@"t_nickName"];
}

+ (void)saveLocalVideo:(BOOL)isLocal
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isLocal] forKey:@"localVideo"];
}

+ (void)saveAppInstall:(BOOL)isFirst
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isFirst] forKey:@"isFirstInstall"];
}

+ (void)saveMsgAudio:(BOOL)isOn
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isOn] forKey:@"imsgAudio"];
}

+ (void)saveMsgVibrate:(BOOL)isOn
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isOn] forKey:@"imsgVibrate"];
}


+ (void)saveRole:(int)t_role
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSString stringWithFormat:@"%d", t_role] forKey:@"t_role"];
}

+ (void)saveVip:(BOOL)t_is_vip
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:t_is_vip] forKey:@"t_is_vip"];
}

+ (void)saveSvip:(BOOL)t_is_svip
{
    if ([self userDefault].t_is_svip == 1 && t_is_svip == 0) {
        [[NSNotificationCenter defaultCenter] postNotificationName:@"CHANGEDSVIP" object:nil];
    }
    [[NSUserDefaults standardUserDefaults] setBool:t_is_svip forKey:@"t_is_svip"];
    
}

+ (void)saveAppOnBack:(BOOL)isOn roomId:(int)roomId socketOnLine:(BOOL)socketOnLine
{
    [[NSUserDefaults standardUserDefaults] setBool:isOn forKey:@"appOnBack"];
//    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isOn] forKey:@"appOnBack"];
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithInt:roomId] forKey:@"roomId"];
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithInt:socketOnLine] forKey:@"socketOnLine"];
}

+ (void)saveStyle:(NSString *)style
{
    [[NSUserDefaults standardUserDefaults] setObject:style forKey:@"style"];
}

+ (void)savePhone:(NSString *)phone
{
    [[NSUserDefaults standardUserDefaults] setObject:phone forKey:@"phone"];
}

+ (void)saveConnet:(BOOL)isConnect
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:isConnect] forKey:@"connectOnLine"];
}

+ (void)saveSex:(NSString *)t_sex
{
    [[NSUserDefaults standardUserDefaults] setObject:t_sex forKey:@"t_sex"];
}

+ (void)saveOnLine:(NSString *)online
{
    [[NSUserDefaults standardUserDefaults] setObject:online forKey:@"online"];
}


+ (void)saveHeadImage:(UIImage *)image
{
    if (image == nil) {
        [[NSUserDefaults standardUserDefaults] setObject:UIImagePNGRepresentation([UIImage imageNamed:@"default"]) forKey:@"t_headImage"];
    }else{
        [[NSUserDefaults standardUserDefaults] setObject:UIImagePNGRepresentation(image) forKey:@"t_headImage"];
    }
}

+ (void)saveEULA:(BOOL)EULA
{
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:EULA] forKey:@"EULA"];
}

- (BOOL)eula
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"EULA"] boolValue];
}

- (int)gold
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"gold"] intValue];
}

- (BOOL)isFirstInstall
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"isFirstInstall"] intValue];
}

- (BOOL)connectOnLine
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"connectOnLine"] boolValue];
}

- (BOOL)msgAudio
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"imsgAudio"] boolValue];
}

- (BOOL)msgVibrate
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"imsgVibrate"] boolValue];
}

- (BOOL)openLocalVideo
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"localVideo"] boolValue];
}

- (NSString *)style
{
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"style"];
}

- (int)t_id
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"t_id"] intValue];
}

- (BOOL)t_is_vip
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"t_is_vip"] boolValue];
}

- (BOOL)t_is_svip {
    return [[NSUserDefaults standardUserDefaults] boolForKey:@"t_is_svip"];
}
- (int)t_role
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"t_role"] intValue];
}
                        
- (int)t_sex
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"t_sex"] boolValue];
}

- (NSString *)phone
{
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"phone"];
}

- (BOOL)online
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"online"] boolValue];
}

- (BOOL)appOnBack
{
    return [[NSUserDefaults standardUserDefaults] boolForKey:@"appOnBack"];
}

- (BOOL)socketOnLine
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"socketOnLine"] boolValue];
}

- (int)roomId
{
    return [[[NSUserDefaults standardUserDefaults] objectForKey:@"roomId"] intValue];
}

- (NSString *)t_nickName {
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"t_nickName"];
}

- (UIImage *)headImage
{
    NSData* imageData = [[NSUserDefaults standardUserDefaults] objectForKey:@"t_headImage"];
    UIImage* image = [UIImage imageWithData:imageData];
    return image;
}

+ (NSDictionary *)propertyListDictionary:(NSDictionary *)dic
{
    NSMutableDictionary *clean = [NSMutableDictionary dictionary];
    [dic enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
        if (![key isKindOfClass:[NSString class]] || obj == nil || obj == [NSNull null]) {
            return;
        }
        if ([obj isKindOfClass:[NSDictionary class]]) {
            clean[key] = [self propertyListDictionary:obj];
        } else if ([obj isKindOfClass:[NSString class]] || [obj isKindOfClass:[NSNumber class]] || [obj isKindOfClass:[NSData class]] || [obj isKindOfClass:[NSDate class]]) {
            clean[key] = obj;
        } else {
            clean[key] = [NSString stringWithFormat:@"%@", obj];
        }
    }];
    return clean;
}

+ (void)saveDic:(NSDictionary *)dic
{
    NSDictionary *safe = [dic isKindOfClass:[NSDictionary class]] ? [self propertyListDictionary:dic] : @{};
    [[NSUserDefaults standardUserDefaults] setObject:safe forKey:@"videochatSocketNoti"];
}

+ (void)saveQQCustomer:(NSString *)qqNum
{
    [[NSUserDefaults standardUserDefaults] setObject:qqNum forKey:@"QQCustomer"];
}

- (NSString *)qqCustomer
{
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"QQCustomer"];
}

- (NSDictionary *)socketdic
{
    return (NSDictionary *)[[NSUserDefaults standardUserDefaults] objectForKey:@"videochatSocketNoti"];

}

+ (void)saveCity:(NSString *)city {
    [[NSUserDefaults standardUserDefaults] setObject:city forKey:@"t_city"];
}

- (NSString *)t_city {
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"t_city"];
}


@end

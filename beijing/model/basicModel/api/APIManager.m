  //
//  APIManager.m
//  mashup
//
//  Created by ANine on 5/20/16.
//  Copyright © 2016 zzh. All rights reserved.
//

#import "APIManager.h"
//#import "Config.h"
//#import "SystemHelper.h"
#import "NSString+Util.h"
#import <AFNetworking.h>
#import <AFNetworkActivityIndicatorManager.h>
#import "RSA.h"
#import "JChatConstants.h"
#import "YLUserDefault.h"
#import "SVProgressHUD.h"
//#import "CoreSVP.h"
#import "LXTAlertView.h"
#import "WelcomeViewController.h"
#import "KJJPushHelper.h"

static CGFloat const TIMEOUT = 100.f;
@implementation APIManager

static AFHTTPSessionManager *_manager;

+ (void)initialize {
    _manager = [AFHTTPSessionManager manager];
    [_manager.requestSerializer willChangeValueForKey:@"timeoutInterval"];
    _manager.requestSerializer.timeoutInterval = TIMEOUT;
    [_manager.requestSerializer didChangeValueForKey:@"timeoutInterval"];
    _manager.responseSerializer = [AFHTTPResponseSerializer serializer];
}

+ (instancetype)manager {
    static APIManager *sharedAccountManagerInstance = nil;
    static dispatch_once_t predicate;
    dispatch_once(&predicate, ^{
        sharedAccountManagerInstance = [[self alloc] init];
    });
    return sharedAccountManagerInstance;
}

+ (void)cancelAllOperation{
    [_manager.operationQueue cancelAllOperations];
}

#pragma - mark private function

+ (void)requestWithChatPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed {
    
    NSMutableDictionary *tokenDic = [NSMutableDictionary dictionaryWithDictionary:param];
    
    if ([YLUserDefault userDefault].t_id > 0) {
        //userId
        [tokenDic setObject:[NSString stringWithFormat:@"%d", [YLUserDefault userDefault].t_id] forKey:@"tokenId"];
    }
    NSString *t_token = [[NSUserDefaults standardUserDefaults] objectForKey:@"T_TOKEN"];
    if (t_token.length > 0) {
        //token
        [tokenDic setObject:[NSString stringWithFormat:@"%@", t_token] forKey:@"t_token"];
    }
    
    //参数dic转json
    NSString *json = [tokenDic JSONString];
    //公钥加密
    NSString *encryptStr = [RSA encryptString:json publicKey:RSAPublicKey];

    NSDictionary *jsonDic = @{@"param":encryptStr};
    [_manager POST:path parameters:jsonDic headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        BOOL isError = NO;
        NSError *jsonError;
        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
        
        if ([resultDict isKindOfClass:[NSDictionary class]]) {
            int code = [[NSString stringWithFormat:@"%@", resultDict[@"m_istatus"]] intValue];
            if (code == -1020) {
                
                NSLog(@"___url:%@", path);
                NSLog(@"___dic:%@", tokenDic);
                NSLog(@"___error :%@", resultDict);
                //登录失效
                [LXTAlertView alertViewDefaultOnlySureWithTitle:@"提示" message:[NSString stringWithFormat:@"%@",resultDict[@"m_strMessage"]] sureHandle:^{
                    [KJJPushHelper deleteAlias];
                    [YLUserDefault saveUserDefault:@"0" t_id:@"0" t_is_vip:@"1" t_role:@"0"];
                    [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"T_TOKEN"];
                    WelcomeViewController *welcomeVC = [[WelcomeViewController alloc] init];
                    UIWindow *window = [[UIApplication sharedApplication] keyWindow];
                    window.rootViewController = welcomeVC;
                }];
                return ;
            }
        }
        if (!isError) {
            success(resultDict);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSLog(@"___error:%@",error);
        [SVProgressHUD showInfoWithStatus:@"请检查网络连接！"];
        if (failed) {
            failed(@"");
        }
    }];
}

+ (void)requestSilentWithChatPath:(NSString *)path Param:(NSDictionary *)param done:(void (^)(NSDictionary *body))done {
    NSMutableDictionary *tokenDic = [NSMutableDictionary dictionaryWithDictionary:param];
    tokenDic[@"tokenId"] = [NSString stringWithFormat:@"%d", [YLUserDefault userDefault].t_id];
    NSString *t_token = [[NSUserDefaults standardUserDefaults] objectForKey:@"T_TOKEN"];
    if (t_token.length > 0) {
        tokenDic[@"t_token"] = t_token;
    }
    NSString *encryptStr = [RSA encryptString:[tokenDic JSONString] publicKey:RSAPublicKey];
    [_manager POST:path parameters:@{@"param":encryptStr ?: @""} headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        id body = responseObject ? [NSJSONSerialization JSONObjectWithData:responseObject options:0 error:nil] : nil;
        done([body isKindOfClass:[NSDictionary class]] ? body : nil);
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSLog(@"___silent error:%@ %@", path, error);
        done(nil);
    }];
}

+ (void)requestGETWithChatPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed {
    NSMutableDictionary *tokenDic = [NSMutableDictionary dictionaryWithDictionary:param];
    NSString *t_token = [[NSUserDefaults standardUserDefaults] objectForKey:@"T_TOKEN"];
    if (t_token.length > 0) {
        [tokenDic setObject:[NSString stringWithFormat:@"%@", t_token] forKey:@"t_token"];
    }
    [_manager GET:path parameters:tokenDic headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        BOOL isError = NO;
        NSError *jsonError;
        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
        
        if ([resultDict isKindOfClass:[NSDictionary class]]) {
            int code = [resultDict[@"m_istatus"] intValue];
            if (code == -1020) {
                //登录失效
                [LXTAlertView alertViewDefaultOnlySureWithTitle:@"提示" message:[NSString stringWithFormat:@"%@",resultDict[@"m_strMessage"]] sureHandle:^{
                    [KJJPushHelper deleteAlias];
                    [YLUserDefault saveUserDefault:@"0" t_id:@"0" t_is_vip:@"1" t_role:@"0"];
                    [[NSUserDefaults standardUserDefaults] setObject:@"" forKey:@"T_TOKEN"];
                    WelcomeViewController *welcomeVC = [[WelcomeViewController alloc] init];
                    UIWindow *window = [[UIApplication sharedApplication] keyWindow];
                    window.rootViewController = welcomeVC;
                }];
                return ;
            }
        }
        
        if (!isError) {
            success(resultDict);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        success(error);
    }];
}


//举报
+ (void)requestWithReportPath:(NSString *)path
                        Param:(NSDictionary *)param
                      success:(void (^)(id dataBody))success
                       failed:(void (^)(NSString *error))failed
{
    [_manager POST:path parameters:param headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        BOOL isError = NO;
        NSError *jsonError;
        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
        
        if (!isError) {
            success(resultDict);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSLog(@"___error:%@",error);
    }];
    
}

+ (void)appendImagesDictionary:(NSDictionary *)dictionary andImageArray:(NSArray *)imageArray andName:(NSString *)name andFileName:(NSString *)fileName andSuccess:(void (^)(id responseObject))success andFail:(void (^)(NSError *error))fail {
    for (int i = 0; i < imageArray.count; i ++) {
        NSString *urlString = [NSString stringWithFormat:@"%@%@",INTERFACEADDRESS,@"/share/uploadAPPFile.html"];
        AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
        manager.requestSerializer = [AFHTTPRequestSerializer serializer];
        manager.responseSerializer = [AFJSONResponseSerializer serializer];
        manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json",
                                                             @"text/html",
                                                             @"image/jpeg",
                                                             @"image/png",
                                                             @"application/octet-stream",
                                                             @"text/json",
                                                             nil];
        
        [manager POST:urlString parameters:dictionary headers:nil constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
            UIImage *image = imageArray[i];
            
            NSData *data = UIImageJPEGRepresentation(image, 0.1);
            
            [formData appendPartWithFileData:data name:[NSString stringWithFormat:@"%@%d",name, i] fileName:[NSString stringWithFormat:@"%@%d.jpg", fileName, i] mimeType:@"image/jpg"];
        } progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
            if (responseObject) {
                NSDictionary *resultDict = (NSDictionary *)responseObject;
                if ([[NSString stringWithFormat:@"%@", resultDict[@"m_istatus"]] intValue] == 1) {
                    NSString *imgUrl = resultDict[@"m_object"];
                    if (success) {
                        success(imgUrl);
                    }
                } else {
                    NSLog(@"____上传图片到服务器失败:%@", resultDict[@"m_strMessage"]);
                }
            }
        } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
            NSLog(@"____上传图片到服务器失败:%@", error);
        }];

    }
}



//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed {
//    [AFNetworkActivityIndicatorManager sharedManager].enabled = YES;
//    NSMutableDictionary *finalParam = [NSMutableDictionary dictionaryWithDictionary:param];
//    [finalParam setObject:systemConfig.app_version forKey:@"version"];
//    [finalParam setObject:system.device_id forKey:@"deviceid"];
//    [finalParam setValue:@"weikuai" forKey:@"app_type"];
//    [finalParam setValue:system.idfvString forKey:@"mac"];
//    [finalParam setValue:system.uuid forKey:@"uuid"];
//    [finalParam setValue:system.uid forKey:@"uid"];
//    [finalParam setObject:@"ios" forKey:@"platform"];
//   
//    NSDictionary *locationDict = [userdefault valueForKey:userLocationInfo];
//    if (locationDict) {
//        if (![[finalParam allKeys] containsObject:@"lat"]) {
//            finalParam[@"lat"] = [NSString getStringWithEmpty:locationDict[@"latitude"]];
//            finalParam[@"lng"] = [NSString getStringWithEmpty:locationDict[@"longitude"]];
//        }
//    }
//    
//    NSString *issimulator = @"1";
//    #if TARGET_IPHONE_SIMULATOR//模拟器
//        issimulator = @"2";
//    #elif TARGET_OS_IPHONE//真机
//        issimulator = @"1";
//    #endif
//    [finalParam setValue:issimulator forKey:@"issimulator"];
//
//    
//    NSLog(@"path %@\nparamJson %@ host: %@",path, finalParam, server_url);
//    
//    
//    
//    if ([path containsString:@"c=login&a=index"] || [path containsString:@"c=lookpassword&a=duanxin"]) {
//        NSString *ts = [NSString stringWithFormat:@"%ld",time(nil)] ;
//        
//        if ([path containsString:server_url]) {
//            path = [path substringFromIndex:server_url.length];
//        }
//        
//        NSString *urltemp = [NSString stringWithFormat:@"/%@&ts=%@&uuid=%@",path,ts,[NSString stringWithFormat:@"%@%@",system.uuid,URL_FIEXED_APPEND_PARAM]];
//        
//        NSString *sign = [urltemp getMd5];
//        
//        path = [NSString stringWithFormat:@"%@%@&ts=%@&uuid=%@&sign=%@",server_url,path,ts,system.uuid,sign];
//    }
//    
//    if (![path hasPrefix:@"http"]) {
//            path = [NSString stringWithFormat:@"%@%@", server_url, path];
//    }
//    
//    [_manager POST:path parameters:finalParam progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
//        BOOL isError = NO;
//        NSError *jsonError;
//        id resultOject = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
//
//        if ([resultOject isKindOfClass:[NSDictionary class]]) {
//            NSDictionary *resultDic = resultOject;
//            if ([[resultDic allKeys] containsObject:@"code"] && [resultOject[@"code"] integerValue] != 1111) {
//                failed([resultOject objectForKey:@"desc"]);
//                isError = YES;
//            }
//            
//            if (!isError) {
//                success(resultOject);
//            }
//        }else{
//            failed(@"该数据异常");
//            isError = YES;
//        }
//        
//    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
//        failed(showSysError(error));
//    }];
//}

//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed failedData:(void (^)(id dataBody))failedData {
//    [AFNetworkActivityIndicatorManager sharedManager].enabled = YES;
//    NSMutableDictionary *finalParam = [NSMutableDictionary dictionaryWithDictionary:param];
//    [finalParam setObject:systemConfig.app_version forKey:@"version"];
//    [finalParam setObject:system.device_id forKey:@"deviceid"];
//    [finalParam setValue:@"weikuai" forKey:@"app_type"];
//    [finalParam setValue:system.idfvString forKey:@"mac"];
//    [finalParam setValue:system.uuid forKey:@"uuid"];
//    [finalParam setValue:system.uid forKey:@"uid"];
//    [finalParam setObject:@"ios" forKey:@"platform"];
//    
//    NSDictionary *locationDict = [userdefault valueForKey:userLocationInfo];
//    if (locationDict) {
//        if (![[finalParam allKeys] containsObject:@"lat"]) {
//            finalParam[@"lat"] = [NSString getStringWithEmpty:locationDict[@"latitude"]];
//            finalParam[@"lng"] = [NSString getStringWithEmpty:locationDict[@"longitude"]];
//        }
//    }
//    
//    NSString *issimulator = @"1";
//#if TARGET_IPHONE_SIMULATOR//模拟器
//    issimulator = @"2";
//#elif TARGET_OS_IPHONE//真机
//    issimulator = @"1";
//#endif
//    [finalParam setValue:issimulator forKey:@"issimulator"];
//    
//    
//    NSLog(@"path %@\nparamJson %@ host: %@",path, finalParam, server_url);
//    if (![path hasPrefix:@"http"]) {
//        path = [NSString stringWithFormat:@"%@%@", server_url, path];
//    }
//    
//    [_manager POST:path parameters:finalParam progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
//        BOOL isError = NO;
//        NSError *jsonError;
//        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
//
//        if ([resultDict[@"code"] integerValue] != 1111) {
//            failed([resultDict objectForKey:@"desc"]);
//            failedData(resultDict);
//            isError = YES;
//        }
//
//        if (!isError) {
//            success(resultDict);
//        }
//    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
//        failed(showSysError(error));
//    }];
//}
//+ (void)requestGETWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed {
//    [AFNetworkActivityIndicatorManager sharedManager].enabled = YES;
//
//
//    NSMutableDictionary *finalParam = [NSMutableDictionary dictionaryWithDictionary:param];
//    [finalParam setObject:systemConfig.app_version forKey:@"version"];
//    [finalParam setObject:system.device_id forKey:@"deviceid"];
//    [finalParam setObject:@"ios" forKey:@"platform"];
//    [finalParam setValue:@"weikuai" forKey:@"app_type"];
//    [finalParam setValue:system.idfvString forKey:@"mac"];
//    [finalParam setValue:system.uuid forKey:@"uuid"];
//    [finalParam setValue:system.uid forKey:@"uid"];
//    NSDictionary *locationDict = [userdefault valueForKey:userLocationInfo];
//    if (locationDict) {
//        if (![[finalParam allKeys] containsObject:@"lat"]) {
//            finalParam[@"lat"] = [NSString getStringWithEmpty:locationDict[@"latitude"]];
//            finalParam[@"lng"] = [NSString getStringWithEmpty:locationDict[@"longitude"]];
//        }
//    }
//    [finalParam addEntriesFromDictionary:param];
//
//    NSString *issimulator = @"1";
//#if TARGET_IPHONE_SIMULATOR//模拟器
//    issimulator = @"2";
//#elif TARGET_OS_IPHONE//真机
//    issimulator = @"1";
//#endif
//    [finalParam setValue:issimulator forKey:@"issimulator"];
//
//
//    
//    if (![path hasPrefix:@"http"]) {
//        path = [NSString stringWithFormat:@"%@%@", server_url, path];
//    }
//    if ([path containsString:@"c=circle&a=index"] ) {
//        NSString *ts = [NSString stringWithFormat:@"%ld",time(nil)] ;
//
//        [finalParam setObject:ts forKey:@"ts"];
//
//        NSString *urlTemp = @"";
//
//        NSEnumerator *enumerator = [finalParam keyEnumerator];
//
//        NSString *key = @"";
//
//        while ((key = [enumerator nextObject])) {
//            NSString * param = finalParam[key];
//            urlTemp = [urlTemp stringByAppendingString:[NSString stringWithFormat:@"&%@=%@",key,param]];
//        }
//
//        urlTemp = [NSString stringWithFormat:@"%@%@%@",@"/?m=mobile&c=circle&a=index", urlTemp,URL_FIEXED_APPEND_PARAM];
//
//        [finalParam setObject:[urlTemp getMd5] forKey:@"sign"];
//    }
//
//    [_manager GET:path parameters:finalParam progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
//        BOOL isError = NO;
//        NSError *jsonError;
//        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
//
//        if ([resultDict[@"code"] integerValue] != 1111) {
//            failed([resultDict objectForKey:@"desc"]);
//            isError = YES;
//        }
//
//        if (!isError) {
//            success(resultDict);
//        }
//    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
//        failed(showSysError(error));
//    }];
//}
//
//
//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param uploadData:(NSArray *(^)(void))uploadBlock success:(void (^)(id))success failed:(void (^)(NSString *))failed {
//    [AFNetworkActivityIndicatorManager sharedManager].enabled = YES;
//    NSMutableDictionary *finalParam = [NSMutableDictionary dictionaryWithDictionary:param];
//    [finalParam setObject:systemConfig.app_version forKey:@"version"];
//    [finalParam setObject:system.device_id forKey:@"deviceid"];
//    [finalParam setValue:@"weikuai" forKey:@"app_type"];
//    [finalParam setValue:system.idfvString forKey:@"mac"];
//    [finalParam setValue:system.uuid forKey:@"uuid"];
//    [finalParam setValue:system.uid forKey:@"uid"];
//    [finalParam setObject:@"ios" forKey:@"platform"];
//    NSString *issimulator = @"1";
//    #if TARGET_IPHONE_SIMULATOR//模拟器
//        issimulator = @"2";
//    #elif TARGET_OS_IPHONE//真机
//        issimulator = @"1";
//    #endif
//    [finalParam setValue:issimulator forKey:@"issimulator"];
//    
//    NSDictionary *locationDict = [userdefault valueForKey:userLocationInfo];
//    if (locationDict) {
//        if (![[finalParam allKeys] containsObject:@"lat"]) {
//            finalParam[@"lat"] = [NSString getStringWithEmpty:locationDict[@"latitude"]];
//            finalParam[@"lng"] = [NSString getStringWithEmpty:locationDict[@"longitude"]];
//        }
//    }
//    
//    NSLog(@"path %@\nparamJson %@",path, finalParam);
//    [_manager POST:[NSString stringWithFormat:@"%@/%@", server_url, path] parameters:finalParam constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
//        NSArray *imgs = uploadBlock();
//        NSString *fileKey = [finalParam[@"contentType"] intValue] != 0 ? @"img[]" : @"file[]";
//        for (NSInteger i = 0; i < imgs.count; i++) {
//            NSDictionary *info = (NSDictionary *)imgs[i];
//            [formData appendPartWithFileData:info[@"imgData"] name:fileKey fileName:info[@"imgName"] mimeType:@"image/jpg"];
//        }
//    } progress:^(NSProgress * _Nonnull uploadProgress) {
//        NSLog(@"%f", uploadProgress.fractionCompleted);
//       
//    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
//        BOOL isError = NO;
//        NSError *jsonError;
//        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
//        if ([resultDict[@"code"] integerValue] != 1111) {
//            failed([resultDict objectForKey:@"desc"]);
//            isError = YES;
//        }
//        
//        if (!isError) {
//            success(resultDict);
//        }
//    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
//        failed(showSysError(error));
//    }];
//}
//
//- (void)requestWithPath1:(NSString *)path Param:(NSDictionary *)param uploadData:(NSArray *(^)(void))uploadBlock success:(void (^)(id))success failed:(void (^)(NSString *))failed {
//    AFHTTPSessionManager *manager = [[AFHTTPSessionManager alloc] initWithBaseURL:[NSURL URLWithString:self.hostName == nil ? server_url : self.hostName]];
//    [manager.requestSerializer willChangeValueForKey:@"timeoutInterval"];
//    manager.requestSerializer.timeoutInterval = TIMEOUT;
//    [manager.requestSerializer didChangeValueForKey:@"timeoutInterval"];
//    manager.responseSerializer = [AFHTTPResponseSerializer serializer];
//    
//    [AFNetworkActivityIndicatorManager sharedManager].enabled = YES;
//    NSMutableDictionary *finalParam = [NSMutableDictionary dictionaryWithDictionary:param];
//    [finalParam setObject:systemConfig.app_version forKey:@"version"];
//    [finalParam setObject:system.device_id forKey:@"deviceid"];
//    [finalParam setValue:@"weikuai" forKey:@"app_type"];
//    [finalParam setValue:system.idfvString forKey:@"mac"];
//    [finalParam setValue:system.uuid forKey:@"uuid"];
//    [finalParam setObject:@"ios" forKey:@"platform"];
//    
//    NSDictionary *locationDict = [userdefault valueForKey:userLocationInfo];
//    if (locationDict) {
//        if (![[finalParam allKeys] containsObject:@"lat"]) {
//            finalParam[@"lat"] = [NSString getStringWithEmpty:locationDict[@"latitude"]];
//            finalParam[@"lng"] = [NSString getStringWithEmpty:locationDict[@"longitude"]];
//        }
//    }
//    
//    NSString *issimulator = @"1";
//    #if TARGET_IPHONE_SIMULATOR//模拟器
//        issimulator = @"2";
//    #elif TARGET_OS_IPHONE//真机
//        issimulator = @"1";
//    #endif
//    [finalParam setValue:issimulator forKey:@"issimulator"];
//    
//    NSLog(@"path %@\nparamJson %@",path, finalParam);
//    [manager POST:path parameters:finalParam constructingBodyWithBlock:^(id<AFMultipartFormData>  _Nonnull formData) {
//        NSArray *imgs = uploadBlock();
//        for (NSInteger i = 0; i < imgs.count; i++) {
//            NSDictionary *info = (NSDictionary *)imgs[i];
//            [formData appendPartWithFileData:info[@"imgData"] name:@"url[]" fileName:info[@"imgName"] mimeType:@"image/jpg"];
//        }
//    } progress:^(NSProgress * _Nonnull uploadProgress) {
//        //                NSLog(@"%f", uploadProgress.fractionCompleted);
//    } success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
//        BOOL isError = NO;
//        NSError *jsonError;
//        NSDictionary *resultDict = [NSJSONSerialization JSONObjectWithData:responseObject options:NSJSONReadingMutableLeaves error:&jsonError];
//        if ([resultDict[@"code"] integerValue] != 1111) {
//            failed([resultDict objectForKey:@"desc"]);
//            isError = YES;
//        }
//        
//        if (!isError) {
//            success(resultDict);
//        }
//    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
//        failed(showSysError(error));
//    }];
//}
//
//- (void)requestDownloadWithPath:(NSString *)path success:(void (^)(NSURL *))success failed:(void (^)(NSString *))failed {
//    AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
//    NSURLSessionDownloadTask *downloadTask = [manager downloadTaskWithRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:path]] progress:nil destination:^NSURL * _Nonnull(NSURL * _Nonnull targetPath, NSURLResponse * _Nonnull response) {
//        return [NSURL fileURLWithPath:[[[systemConfig.documentPath stringByAppendingPathComponent:@"voices"] stringByAppendingPathComponent:[path lastPathComponent]] stringByAppendingString:@".spx"]];
//    } completionHandler:^(NSURLResponse * _Nonnull response, NSURL * _Nullable filePath, NSError * _Nullable error) {
//        success(filePath);
//    }];
//    [downloadTask resume];
//}

@end

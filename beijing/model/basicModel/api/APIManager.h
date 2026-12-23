//
//  APIManager.h
//  mashup
//
//  Created by ANine on 5/20/16.
//  Copyright © 2016 zzh. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef void(^success)(id dataObject);
typedef void(^failed)(NSString *error);

@interface APIManager : NSObject

@property (copy) NSString *hostName;

+ (instancetype)manager;

+ (void)cancelAllOperation;

+ (void)requestWithChatPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;

/// 后台请求：不弹任何提示；无论成败必回调一次（主线程），网络失败或响应不是对象时 body 为 nil
+ (void)requestSilentWithChatPath:(NSString *)path Param:(NSDictionary *)param done:(void (^)(NSDictionary *body))done;

+ (void)requestGETWithChatPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;

//举报
+ (void)requestWithReportPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;

//上传图片到服务器
+ (void)appendImagesDictionary:(NSDictionary *)dictionary andImageArray:(NSArray *)imageArray andName:(NSString *)name andFileName:(NSString *)fileName andSuccess:(void (^)(id responseObject))success andFail:(void (^)(NSError *error))fail;

//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;
//
//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed failedData:(void (^)(id dataBody))failedData ;
//
//+ (void)requestGETWithPath:(NSString *)path Param:(NSDictionary *)param success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;
//
//+ (void)requestWithPath:(NSString *)path Param:(NSDictionary *)param uploadData:(NSArray *(^)(void))uploadBlock success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;
//
//- (void)requestWithPath1:(NSString *)path Param:(NSDictionary *)param uploadData:(NSArray *(^)(void))uploadBlock success:(void (^)(id dataBody))success failed:(void (^)(NSString *error))failed;
//
//- (void)requestDownloadWithPath:(NSString *)path success:(void(^)(NSURL *filePathUrl))success failed:(void(^)(NSString *error))failed;

@end

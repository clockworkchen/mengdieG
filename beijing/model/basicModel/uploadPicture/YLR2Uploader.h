//
//  YLR2Uploader.h
//  beijing
//
//  Cloudflare R2 预签名直传。规范对齐 global-app：
//  POST /app/getUploadUrl.html -> PUT uploadUrl -> 业务使用 fileUrl。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^YLR2UploadSuccess)(NSString *fileUrl);
typedef void(^YLR2UploadFailure)(NSString *message);
typedef void(^YLR2UploadProgress)(long long done, long long total);

@interface YLR2UploadTicket : NSObject
@property (nonatomic, copy) NSString *uploadUrl;
@property (nonatomic, copy) NSString *method;
@property (nonatomic, copy) NSDictionary *headers;
@property (nonatomic, copy) NSString *fileUrl;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, assign) NSInteger expireSeconds;
@property (nonatomic, assign) unsigned long long contentLength;
@end

@interface YLR2Uploader : NSObject

/// 解析 getUploadUrl 响应。成功返回 ticket，失败返回 nil 并写出原因。
+ (nullable YLR2UploadTicket *)ticketFromResponse:(nullable NSDictionary *)response
                                     errorMessage:(NSString * _Nullable * _Nullable)errorMessage;

/// 从文件名提取小写后缀，不含点。
+ (NSString *)fileExtensionFromName:(NSString *)fileName;

/// fileType: image / audio / video
+ (void)uploadFileAtPath:(NSString *)filePath
                fileType:(NSString *)fileType
                 success:(YLR2UploadSuccess)success
                 failure:(YLR2UploadFailure)failure;

+ (void)uploadFileAtPath:(NSString *)filePath
                fileType:(NSString *)fileType
                progress:(nullable YLR2UploadProgress)progress
                 success:(YLR2UploadSuccess)success
                 failure:(YLR2UploadFailure)failure;

@end

NS_ASSUME_NONNULL_END

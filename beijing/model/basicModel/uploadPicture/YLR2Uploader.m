//
//  YLR2Uploader.m
//  beijing
//

#import "YLR2Uploader.h"
#import "APIManager.h"
#import "DefineConstants.h"
#import "YLUserDefault.h"

@implementation YLR2UploadTicket
@end

static NSMutableSet<NSURLSession *> *YLR2InflightSessions(void)
{
    static NSMutableSet<NSURLSession *> *sessions;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sessions = [NSMutableSet set];
    });
    return sessions;
}

@interface YLR2UploadSessionDelegate : NSObject <NSURLSessionTaskDelegate, NSURLSessionDataDelegate>
@property (nonatomic, copy) YLR2UploadProgress progress;
@property (nonatomic, copy) void (^completion)(NSData *data, NSURLResponse *response, NSError *error);
@property (nonatomic, strong) NSMutableData *responseData;
@end

@implementation YLR2UploadSessionDelegate

- (instancetype)init
{
    self = [super init];
    if (self) {
        _responseData = [NSMutableData data];
    }
    return self;
}

- (void)URLSession:(NSURLSession *)session
              task:(NSURLSessionTask *)task
   didSendBodyData:(int64_t)bytesSent
    totalBytesSent:(int64_t)totalBytesSent
totalBytesExpectedToSend:(int64_t)totalBytesExpectedToSend
{
    if (self.progress) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.progress(totalBytesSent, totalBytesExpectedToSend);
        });
    }
}

- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)dataTask didReceiveData:(NSData *)data
{
    [self.responseData appendData:data];
}

- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error
{
    if (self.completion) {
        self.completion(self.responseData, task.response, error);
    }
    [session finishTasksAndInvalidate];
    @synchronized (YLR2InflightSessions()) {
        [YLR2InflightSessions() removeObject:session];
    }
}

@end

@implementation YLR2Uploader

+ (NSString *)fileExtensionFromName:(NSString *)fileName
{
    NSString *name = fileName.lastPathComponent ?: @"";
    NSRange dot = [name rangeOfString:@"." options:NSBackwardsSearch];
    if (dot.location == NSNotFound || dot.location + 1 >= name.length) {
        return @"";
    }
    return [[name substringFromIndex:dot.location + 1] lowercaseString];
}

+ (YLR2UploadTicket *)ticketFromResponse:(NSDictionary *)response errorMessage:(NSString **)errorMessage
{
    if (![response isKindOfClass:[NSDictionary class]]) {
        if (errorMessage) {
            *errorMessage = @"存储服务未就绪";
        }
        return nil;
    }

    int status = [[NSString stringWithFormat:@"%@", response[@"m_istatus"] ?: @"0"] intValue];
    if (status == 0) {
        if (errorMessage) {
            *errorMessage = @"存储服务未就绪";
        }
        return nil;
    }
    if (status != 1) {
        NSString *message = [NSString stringWithFormat:@"%@", response[@"m_strMessage"] ?: @""];
        if (message.length == 0 || [message isEqualToString:@"(null)"]) {
            message = @"获取上传地址失败";
        }
        if (errorMessage) {
            *errorMessage = message;
        }
        return nil;
    }

    id object = response[@"m_object"];
    if (![object isKindOfClass:[NSDictionary class]]) {
        if (errorMessage) {
            *errorMessage = @"存储服务未就绪";
        }
        return nil;
    }

    NSDictionary *payload = (NSDictionary *)object;
    NSString *uploadUrl = [NSString stringWithFormat:@"%@", payload[@"uploadUrl"] ?: @""];
    NSString *fileUrl = [NSString stringWithFormat:@"%@", payload[@"fileUrl"] ?: @""];
    NSString *contentType = nil;
    NSString *contentLength = nil;
    if ([payload[@"headers"] isKindOfClass:[NSDictionary class]]) {
        NSDictionary *headers = payload[@"headers"];
        for (NSString *key in headers) {
            if ([key caseInsensitiveCompare:@"Content-Type"] == NSOrderedSame) {
                contentType = [NSString stringWithFormat:@"%@", headers[key]];
            } else if ([key caseInsensitiveCompare:@"Content-Length"] == NSOrderedSame) {
                contentLength = [NSString stringWithFormat:@"%@", headers[key]];
            }
        }
    }
    if (uploadUrl.length == 0 || [uploadUrl isEqualToString:@"(null)"] ||
        fileUrl.length == 0 || [fileUrl isEqualToString:@"(null)"] ||
        contentType.length == 0 || [contentType isEqualToString:@"(null)"]) {
        if (errorMessage) {
            *errorMessage = @"获取上传地址失败";
        }
        return nil;
    }

    YLR2UploadTicket *ticket = [YLR2UploadTicket new];
    ticket.uploadUrl = uploadUrl;
    ticket.fileUrl = fileUrl;
    ticket.method = [NSString stringWithFormat:@"%@", payload[@"method"] ?: @"PUT"];
    ticket.key = [NSString stringWithFormat:@"%@", payload[@"key"] ?: @""];
    ticket.expireSeconds = [[NSString stringWithFormat:@"%@", payload[@"expireSeconds"] ?: @"600"] integerValue];
    if ([payload[@"headers"] isKindOfClass:[NSDictionary class]]) {
        ticket.headers = payload[@"headers"];
    } else {
        ticket.headers = @{};
    }
    if (contentLength.length > 0 && ![contentLength isEqualToString:@"(null)"]) {
        ticket.contentLength = (unsigned long long)[contentLength longLongValue];
    }
    return ticket;
}

+ (NSDictionary<NSString *, NSArray<NSString *> *> *)allowedExtensions
{
    return @{
        @"image": @[@"jpg", @"jpeg", @"png", @"webp", @"gif"],
        @"audio": @[@"mp3", @"m4a", @"aac", @"amr", @"wav"],
        @"video": @[@"mp4", @"mov"]
    };
}

+ (unsigned long long)maxSizeForFileType:(NSString *)fileType
{
    if ([fileType isEqualToString:@"image"]) {
        return 10ULL * 1024ULL * 1024ULL;
    }
    if ([fileType isEqualToString:@"audio"]) {
        return 20ULL * 1024ULL * 1024ULL;
    }
    if ([fileType isEqualToString:@"video"]) {
        return 200ULL * 1024ULL * 1024ULL;
    }
    return 0;
}

+ (NSString *)contentTypeForExtension:(NSString *)ext fileType:(NSString *)fileType headers:(NSDictionary *)headers
{
    NSString *fromServer = nil;
    for (NSString *key in headers) {
        if ([key caseInsensitiveCompare:@"Content-Type"] == NSOrderedSame) {
            fromServer = [NSString stringWithFormat:@"%@", headers[key]];
            break;
        }
    }
    if (fromServer.length > 0 && ![fromServer isEqualToString:@"(null)"]) {
        return fromServer;
    }

    NSDictionary *map = @{
        @"jpg": @"image/jpeg",
        @"jpeg": @"image/jpeg",
        @"png": @"image/png",
        @"webp": @"image/webp",
        @"gif": @"image/gif",
        @"mp3": @"audio/mpeg",
        @"m4a": @"audio/mp4",
        @"aac": @"audio/aac",
        @"amr": @"audio/amr",
        @"wav": @"audio/wav",
        @"mp4": @"video/mp4",
        @"mov": @"video/quicktime"
    };
    NSString *mapped = map[ext.lowercaseString];
    if (mapped.length > 0) {
        return mapped;
    }
    if ([fileType isEqualToString:@"image"]) {
        return @"image/jpeg";
    }
    if ([fileType isEqualToString:@"audio"]) {
        return @"audio/mpeg";
    }
    if ([fileType isEqualToString:@"video"]) {
        return @"video/mp4";
    }
    return @"application/octet-stream";
}

+ (void)uploadFileAtPath:(NSString *)filePath
                fileType:(NSString *)fileType
                 success:(YLR2UploadSuccess)success
                 failure:(YLR2UploadFailure)failure
{
    [self uploadFileAtPath:filePath fileType:fileType progress:nil success:success failure:failure];
}

+ (void)uploadFileAtPath:(NSString *)filePath
                fileType:(NSString *)fileType
                progress:(YLR2UploadProgress)progress
                 success:(YLR2UploadSuccess)success
                 failure:(YLR2UploadFailure)failure
{
    NSFileManager *fm = [NSFileManager defaultManager];
    if (filePath.length == 0 || ![fm fileExistsAtPath:filePath]) {
        if (failure) {
            failure(@"文件不存在");
        }
        return;
    }

    NSDictionary *attrs = [fm attributesOfItemAtPath:filePath error:nil];
    unsigned long long fileSize = [attrs fileSize];
    if (fileSize == 0) {
        if (failure) {
            failure(@"文件不存在");
        }
        return;
    }

    NSString *fileExt = [self fileExtensionFromName:filePath];
    NSArray<NSString *> *allowed = [self allowedExtensions][fileType ?: @""];
    if (fileExt.length == 0 || allowed.count == 0 || ![allowed containsObject:fileExt]) {
        if (failure) {
            failure(@"不支持的文件类型");
        }
        return;
    }
    unsigned long long maxSize = [self maxSizeForFileType:fileType];
    if (maxSize > 0 && fileSize > maxSize) {
        if (failure) {
            failure([NSString stringWithFormat:@"文件大小超出限制（最大 %lluMB）", maxSize / (1024ULL * 1024ULL)]);
        }
        return;
    }
    NSString *urlStr = [NSString stringWithFormat:@"%@%@", INTERFACEADDRESS, @"/app/getUploadUrl.html"];
    NSMutableDictionary *param = [@{
        @"fileType": fileType ?: @"",
        @"fileExt": fileExt,
        @"fileSize": @(fileSize)
    } mutableCopy];
    if ([YLUserDefault userDefault].t_id > 0) {
        param[@"userId"] = @([YLUserDefault userDefault].t_id);
    }

    [APIManager requestWithChatPath:urlStr Param:param success:^(id dataBody) {
        NSString *errorMessage = nil;
        YLR2UploadTicket *ticket = [self ticketFromResponse:dataBody errorMessage:&errorMessage];
        if (!ticket) {
            if (failure) {
                failure(errorMessage ?: @"存储服务未就绪");
            }
            return;
        }
        if (ticket.contentLength > 0 && ticket.contentLength != fileSize) {
            if (failure) {
                failure(@"获取上传地址失败");
            }
            return;
        }
        [self putFileAtPath:filePath ticket:ticket fileType:fileType progress:progress success:success failure:failure];
    } failed:^(NSString *error) {
        if (failure) {
            failure(error.length > 0 ? error : @"存储服务未就绪");
        }
    }];
}

+ (void)putFileAtPath:(NSString *)filePath
               ticket:(YLR2UploadTicket *)ticket
             fileType:(NSString *)fileType
             progress:(YLR2UploadProgress)progress
              success:(YLR2UploadSuccess)success
              failure:(YLR2UploadFailure)failure
{
    NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:filePath error:nil];
    unsigned long long fileSize = [attrs fileSize];
    if (fileSize == 0) {
        if (failure) {
            failure(@"文件不存在");
        }
        return;
    }

    NSString *ext = [self fileExtensionFromName:filePath];
    NSString *contentType = [self contentTypeForExtension:ext fileType:fileType headers:ticket.headers];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:ticket.uploadUrl]];
    request.HTTPMethod = @"PUT";
    request.timeoutInterval = 120;
    [request setValue:contentType forHTTPHeaderField:@"Content-Type"];
    [request setValue:[NSString stringWithFormat:@"%llu", fileSize] forHTTPHeaderField:@"Content-Length"];

    NSURLSessionConfiguration *config = [NSURLSessionConfiguration ephemeralSessionConfiguration];
    config.timeoutIntervalForRequest = 120;
    config.timeoutIntervalForResource = 180;
    YLR2UploadSessionDelegate *delegate = [YLR2UploadSessionDelegate new];
    delegate.progress = progress;
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config delegate:delegate delegateQueue:nil];
    @synchronized (YLR2InflightSessions()) {
        [YLR2InflightSessions() addObject:session];
    }
    delegate.completion = ^(NSData *responseData, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                if (failure) {
                    failure(error.localizedDescription ?: @"上传失败");
                }
                return;
            }
            if (http.statusCode != 200) {
                if (failure) {
                    failure([NSString stringWithFormat:@"上传失败(%ld)", (long)http.statusCode]);
                }
                return;
            }
            if (success) {
                success(ticket.fileUrl);
            }
        });
    };
    NSURLSessionUploadTask *task = [session uploadTaskWithRequest:request fromFile:[NSURL fileURLWithPath:filePath]];
    [task resume];
}

@end

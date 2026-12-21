//
//  YLR2Uploader.m
//  beijing
//

#import "YLR2Uploader.h"
#import "APIManager.h"
#import "DefineConstants.h"

@implementation YLR2UploadTicket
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
    if (status != 1) {
        NSString *message = [NSString stringWithFormat:@"%@", response[@"m_strMessage"] ?: @""];
        if (message.length == 0 || [message isEqualToString:@"(null)"]) {
            message = @"存储服务未就绪";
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
    if (uploadUrl.length == 0 || [uploadUrl isEqualToString:@"(null)"] ||
        fileUrl.length == 0 || [fileUrl isEqualToString:@"(null)"]) {
        if (errorMessage) {
            *errorMessage = @"存储服务未就绪";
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
    return ticket;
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
    NSString *urlStr = [NSString stringWithFormat:@"%@%@", INTERFACEADDRESS, @"/app/getUploadUrl.html"];
    NSDictionary *param = @{
        @"fileType": fileType ?: @"",
        @"fileExt": fileExt ?: @"",
        @"fileSize": @(fileSize)
    };

    [APIManager requestWithChatPath:urlStr Param:param success:^(id dataBody) {
        NSString *errorMessage = nil;
        YLR2UploadTicket *ticket = [self ticketFromResponse:dataBody errorMessage:&errorMessage];
        if (!ticket) {
            if (failure) {
                failure(errorMessage ?: @"存储服务未就绪");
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
    NSData *data = [NSData dataWithContentsOfFile:filePath];
    if (data.length == 0) {
        if (failure) {
            failure(@"文件不存在");
        }
        return;
    }

    NSString *ext = [self fileExtensionFromName:filePath];
    NSString *contentType = [self contentTypeForExtension:ext fileType:fileType headers:ticket.headers];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:ticket.uploadUrl]];
    request.HTTPMethod = ticket.method.length > 0 ? ticket.method : @"PUT";
    request.timeoutInterval = 120;
    [request setValue:contentType forHTTPHeaderField:@"Content-Type"];
    [request setValue:[NSString stringWithFormat:@"%lu", (unsigned long)data.length] forHTTPHeaderField:@"Content-Length"];
    request.HTTPBody = data;

    NSURLSessionConfiguration *config = [NSURLSessionConfiguration ephemeralSessionConfiguration];
    config.timeoutIntervalForRequest = 120;
    config.timeoutIntervalForResource = 180;
    NSURLSession *session = [NSURLSession sessionWithConfiguration:config];
    NSURLSessionDataTask *task = [session dataTaskWithRequest:request completionHandler:^(NSData *responseData, NSURLResponse *response, NSError *error) {
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (progress) {
                progress((long long)data.length, (long long)data.length);
            }
            if (error) {
                if (failure) {
                    failure(error.localizedDescription ?: @"上传失败");
                }
                return;
            }
            if (http.statusCode < 200 || http.statusCode >= 300) {
                if (failure) {
                    failure([NSString stringWithFormat:@"上传失败(%ld)", (long)http.statusCode]);
                }
                return;
            }
            if (success) {
                success(ticket.fileUrl);
            }
        });
        [session finishTasksAndInvalidate];
    }];
    [task resume];
}

@end

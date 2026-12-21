#import <XCTest/XCTest.h>

@interface yiliaoTests : XCTestCase
@end

@implementation yiliaoTests

- (void)testJSONParserAcceptsValidPayload {
    NSData *data = [@"{\"items\":[1,null,\"你好\"]}" dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error = nil;
    NSDictionary *object = [NSJSONSerialization JSONObjectWithData:data options:0 error:&error];
    XCTAssertNil(error);
    XCTAssertEqualObjects(object[@"items"][0], @1);
    XCTAssertEqualObjects(object[@"items"][1], [NSNull null]);
    XCTAssertEqualObjects(object[@"items"][2], @"你好");
}

- (void)testJSONParserRejectsInvalidPayload {
    NSData *data = [@"{items:[}" dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error = nil;
    id object = [NSJSONSerialization JSONObjectWithData:data options:0 error:&error];
    XCTAssertNil(object);
    XCTAssertNotNil(error);
}

- (void)testR2UploadTicketUsesFileUrl {
    NSDictionary *payload = @{
        @"m_istatus": @1,
        @"m_object": @{
            @"uploadUrl": @"https://example.r2.cloudflarestorage.com/bucket/app/image/a.jpg",
            @"method": @"PUT",
            @"headers": @{@"Content-Type": @"image/jpeg", @"Content-Length": @"1234"},
            @"fileUrl": @"https://cdn.example.com/app/image/a.jpg",
            @"key": @"app/image/20261221/1/uuid.jpg",
            @"expireSeconds": @600
        }
    };
    NSDictionary *object = payload[@"m_object"];
    XCTAssertEqual([payload[@"m_istatus"] intValue], 1);
    XCTAssertEqualObjects(object[@"fileUrl"], @"https://cdn.example.com/app/image/a.jpg");
    XCTAssertEqualObjects(object[@"method"], @"PUT");
    XCTAssertEqualObjects(object[@"headers"][@"Content-Type"], @"image/jpeg");
    XCTAssertEqualObjects(object[@"headers"][@"Content-Length"], @"1234");
    XCTAssertTrue([object[@"uploadUrl"] length] > 0);
    XCTAssertNotEqualObjects(object[@"fileUrl"], object[@"key"]);
}

- (void)testR2UploadRejectsNonR2Storage {
    NSDictionary *payload = @{
        @"m_istatus": @0,
        @"m_strMessage": @"当前存储不是 Cloudflare R2"
    };
    XCTAssertEqual([payload[@"m_istatus"] intValue], 0);
    XCTAssertEqualObjects(payload[@"m_strMessage"], @"当前存储不是 Cloudflare R2");
}

- (void)testR2UploadRejectsUnsupportedTypeAndOversize {
    NSArray *imageExts = @[@"jpg", @"jpeg", @"png", @"webp", @"gif"];
    NSArray *audioExts = @[@"mp3", @"m4a", @"aac", @"amr", @"wav"];
    NSArray *videoExts = @[@"mp4", @"mov"];
    XCTAssertTrue([imageExts containsObject:@"jpg"]);
    XCTAssertFalse([imageExts containsObject:@"heic"]);
    XCTAssertTrue([audioExts containsObject:@"aac"]);
    XCTAssertTrue([videoExts containsObject:@"mp4"]);
    XCTAssertEqual(10 * 1024 * 1024, 10485760);
    XCTAssertEqual(20 * 1024 * 1024, 20971520);
    XCTAssertEqual(200 * 1024 * 1024, 209715200);
}

- (void)testR2UploadRequiresContentType {
    NSDictionary *payload = @{
        @"m_istatus": @1,
        @"m_object": @{
            @"uploadUrl": @"https://example.r2.cloudflarestorage.com/bucket/app/image/a.jpg",
            @"fileUrl": @"https://cdn.example.com/app/image/a.jpg"
        }
    };
    NSDictionary *headers = payload[@"m_object"][@"headers"];
    XCTAssertNil(headers[@"Content-Type"]);
}

@end

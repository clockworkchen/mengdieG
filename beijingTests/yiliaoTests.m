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

@end

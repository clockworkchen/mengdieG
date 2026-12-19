#import "SBJsonParser.h"

int main(void) {
    @autoreleasepool {
        SBJsonParser *parser = [SBJsonParser new];
        NSDictionary *expected = @{@"items": @[@1, [NSNull null], @"你好"]};
        if (![[parser objectWithString:@"{\"items\":[1,null,\"你好\"]}"] isEqual:expected]) return 1;
        if ([parser objectWithString:@"{\"items\":[}"] != nil) return 1;
        return 0;
    }
}

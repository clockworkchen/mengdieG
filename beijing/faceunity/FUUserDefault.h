//
//  FUUserDefault.h
//  beijing
//
//  Created by 黎 涛 on 2019/7/30.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface FUUserDefault : NSObject

+ (void)setDefaultFU;
+ (void)saveFUManager;
+ (void)setFUManager;
+ (void)loadFilterWithPixelBuffer:(CVPixelBufferRef)pixelBuffer;

@end


NS_ASSUME_NONNULL_END

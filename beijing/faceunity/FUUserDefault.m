//
//  FUUserDefault.m
//  beijing
//
//  Created by 黎 涛 on 2019/7/30.
//  Copyright © 2019 zhou last. All rights reserved.
//

#import "FUUserDefault.h"
#import "FUManager.h"

@implementation FUUserDefault


+ (void)setDefaultFU {
    if ([[[NSUserDefaults standardUserDefaults] objectForKey:@"ISSETfU"] isEqualToString:@"YES"]) {
        return;
    }
    NSMutableDictionary *FUManagerDic = [NSMutableDictionary dictionary];
    [FUManagerDic setObject:@"1" forKey:@"skinDetectEnable"];
    [FUManagerDic setObject:@"0" forKey:@"blurShape"];
    [FUManagerDic setObject:@"0.700000" forKey:@"blurLevel"];
    [FUManagerDic setObject:@"0.300000" forKey:@"whiteLevel"];
    [FUManagerDic setObject:@"0.300000" forKey:@"redLevel"];
    [FUManagerDic setObject:@"0.700000" forKey:@"eyelightingLevel"];
    [FUManagerDic setObject:@"0.700000" forKey:@"beautyToothLevel"];
    [FUManagerDic setObject:@"0.500000" forKey:@"vLevel"];
    [FUManagerDic setObject:@"0.000000" forKey:@"eggLevel"];
    [FUManagerDic setObject:@"0.000000" forKey:@"narrowLevel"];
    [FUManagerDic setObject:@"0.000000" forKey:@"smallLevel"];
    [FUManagerDic setObject:@"0.400000" forKey:@"enlargingLevel"];
    [FUManagerDic setObject:@"0.000000" forKey:@"thinningLevel"];
    [FUManagerDic setObject:@"0.300000" forKey:@"jewLevel"];
    [FUManagerDic setObject:@"0.300000" forKey:@"foreheadLevel"];
    [FUManagerDic setObject:@"0.500000" forKey:@"noseLevel"];
    [FUManagerDic setObject:@"0.400000" forKey:@"mouthLevel"];
    [FUManagerDic setObject:@"fennen1" forKey:@"selectedFilter"];
    [FUManagerDic setObject:@"0.700000" forKey:@"selectedFilterLevel"];
    
    [[NSUserDefaults standardUserDefaults] setObject:FUManagerDic forKey:@"FUManagerDic"];
    
    [[NSUserDefaults standardUserDefaults] setObject:@"YES" forKey:@"ISSETfU"];
}

+ (void)saveFUManager {
    NSMutableDictionary *FUManagerDic = [NSMutableDictionary dictionary];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%d", [FUManager shareManager].skinDetectEnable] forKey:@"skinDetectEnable"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%ld", [FUManager shareManager].blurShape] forKey:@"blurShape"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].blurLevel] forKey:@"blurLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].whiteLevel] forKey:@"whiteLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].redLevel] forKey:@"redLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].eyelightingLevel] forKey:@"eyelightingLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].beautyToothLevel] forKey:@"beautyToothLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].vLevel] forKey:@"vLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].eggLevel] forKey:@"eggLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].narrowLevel] forKey:@"narrowLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].smallLevel] forKey:@"smallLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].enlargingLevel] forKey:@"enlargingLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].thinningLevel] forKey:@"thinningLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].jewLevel] forKey:@"jewLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].foreheadLevel] forKey:@"foreheadLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].noseLevel] forKey:@"noseLevel"];
    [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].mouthLevel] forKey:@"mouthLevel"];
    if ([FUManager shareManager].selectedFilter.length > 0) {
        [FUManagerDic setObject:[NSString stringWithFormat:@"%@", [FUManager shareManager].selectedFilter] forKey:@"selectedFilter"];
        [FUManagerDic setObject:[NSString stringWithFormat:@"%f", [FUManager shareManager].selectedFilterLevel] forKey:@"selectedFilterLevel"];
    }
    
    [[NSUserDefaults standardUserDefaults] setObject:FUManagerDic forKey:@"FUManagerDic"];
}

+ (void)setFUManager {
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"FUManagerDic"] == nil) {
        return;
    }
    NSDictionary *FUManagerDic = [[NSUserDefaults standardUserDefaults] objectForKey:@"FUManagerDic"];
    [FUManager shareManager].skinDetectEnable = [FUManagerDic[@"skinDetectEnable"] boolValue];
    [FUManager shareManager].blurShape = [FUManagerDic[@"blurShape"] integerValue];
    [FUManager shareManager].blurLevel = [FUManagerDic[@"blurLevel"] doubleValue];
    [FUManager shareManager].whiteLevel = [FUManagerDic[@"whiteLevel"] doubleValue];
    [FUManager shareManager].redLevel = [FUManagerDic[@"redLevel"] doubleValue];
    [FUManager shareManager].eyelightingLevel = [FUManagerDic[@"eyelightingLevel"] doubleValue];
    [FUManager shareManager].beautyToothLevel = [FUManagerDic[@"beautyToothLevel"] doubleValue];
    [FUManager shareManager].vLevel = [FUManagerDic[@"vLevel"] doubleValue];
    [FUManager shareManager].eggLevel = [FUManagerDic[@"eggLevel"] doubleValue];
    [FUManager shareManager].narrowLevel = [FUManagerDic[@"narrowLevel"] doubleValue];
    [FUManager shareManager].smallLevel = [FUManagerDic[@"smallLevel"] doubleValue];
    [FUManager shareManager].enlargingLevel = [FUManagerDic[@"enlargingLevel"] doubleValue];
    [FUManager shareManager].thinningLevel = [FUManagerDic[@"thinningLevel"] doubleValue];
    [FUManager shareManager].jewLevel = [FUManagerDic[@"jewLevel"] doubleValue];
    [FUManager shareManager].foreheadLevel = [FUManagerDic[@"foreheadLevel"] doubleValue];
    [FUManager shareManager].noseLevel = [FUManagerDic[@"noseLevel"] doubleValue];
    [FUManager shareManager].mouthLevel = [FUManagerDic[@"mouthLevel"] doubleValue];
    if (FUManagerDic[@"selectedFilter"] != nil) {
        [FUManager shareManager].selectedFilter = FUManagerDic[@"selectedFilter"];
        [FUManager shareManager].selectedFilterLevel = [FUManagerDic[@"selectedFilterLevel"] doubleValue];
    }
    
}

+ (void)loadFilterWithPixelBuffer:(CVPixelBufferRef)pixelBuffer {
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"FUManagerDic"] == nil) {
        return;
    }
    if (pixelBuffer == nil) {
        return;
    }
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) {
        NSLog(@"___________没得相机权限");
        return;
    }
    [self setFUManager];
    [[FUManager shareManager] loadFilter];
    [[FUManager shareManager] renderItemsToPixelBuffer:pixelBuffer];
}



@end

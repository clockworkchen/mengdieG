//
//  YLUploadImageExtension.m
//  beijing
//
//  Created by zhou last on 2018/7/3.
//  Copyright © 2018年 zhou last. All rights reserved.
//

#import "YLUploadImageExtension.h"
#import "YLR2Uploader.h"
#import <SVProgressHUD.h>

@interface YLUploadImageExtension ()

@property (nonatomic ,strong) YLUploadImageFinish uplodBlock;

@end

@implementation YLUploadImageExtension

+ (id)shareInstance
{
    static YLUploadImageExtension *choosePicture = nil;

    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (!choosePicture) {
            choosePicture = [YLUploadImageExtension new];
        }
    });

    return choosePicture;
}

#pragma mark ---- 上传单张照片
- (void)uploadImage:(UIImage *)pickImage uplodImageblock:(YLUploadImageFinish)block
{
    _uplodBlock = block;
    NSData *jpegData = UIImageJPEGRepresentation(pickImage, 1.0);
    NSString *tempPath = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"yl-upload-%@.jpg", [[NSUUID UUID] UUIDString]]];
    [jpegData writeToFile:tempPath atomically:YES];

    __weak typeof(self) weakSelf = self;
    [YLR2Uploader uploadFileAtPath:tempPath fileType:@"image" success:^(NSString *fileUrl) {
        [[NSFileManager defaultManager] removeItemAtPath:tempPath error:nil];
        if (weakSelf.uplodBlock) {
            weakSelf.uplodBlock(fileUrl);
        }
    } failure:^(NSString *message) {
        [[NSFileManager defaultManager] removeItemAtPath:tempPath error:nil];
        NSLog(@"R2 图片上传失败: %@", message);
        dispatch_async(dispatch_get_main_queue(), ^{
            [SVProgressHUD showInfoWithStatus:message.length > 0 ? message : @"上传失败"];
            if (weakSelf.uplodBlock) {
                weakSelf.uplodBlock(@"");
            }
        });
    }];
}

#pragma mark ---- 上传多张照片
- (void)uploadKindsOfPictures:(NSMutableArray *)pictureArray block:(YLUploadImageFinish)block
{
    dispatch_queue_t queue =dispatch_get_global_queue(0,0);
    dispatch_group_t group =dispatch_group_create();

    __block int index = 0;
    __block NSString *uploadImagePath = @"";
    for (UIImage *image in pictureArray) {
        dispatch_group_enter(group);

        dispatch_group_async(group, queue, ^{
            [[YLUploadImageExtension shareInstance] uploadImage:image uplodImageblock:^(NSString *backImageUrl) {
            if (uploadImagePath.length == 0) {
                uploadImagePath = [uploadImagePath stringByAppendingString:backImageUrl];

                index ++;
                dispatch_group_leave(group);
            }else{
                uploadImagePath = [uploadImagePath stringByAppendingString:[NSString stringWithFormat:@",%@",backImageUrl]];

                index ++;
                dispatch_group_leave(group);
            }
            }];
        });
    }

    dispatch_group_notify(group,dispatch_get_main_queue(), ^{
        block(uploadImagePath);
    });
}

@end

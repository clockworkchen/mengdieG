//
//  FUCameraManager.m
//  beijing
//
//  Created by 黎 涛 on 2020/11/23.
//  Copyright © 2020 zhou last. All rights reserved.
//

#import "FUCameraManager.h"
#import "AgoraManager.h"

@implementation FUCameraManager

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cameraIsFront = YES;
        self.isChatLived = NO;
    }
    return self;
}

- (void)startCapture {
    [[AgoraManager shareManager] setVideoEncoderMirrorMode:AgoraVideoMirrorModeEnabled];
    [self.mCamera startCapture];
}

- (void)stopCapture {
    [self.mCamera stopCapture];
}

- (void)switchCamera {
    _cameraIsFront = !_cameraIsFront;
    [_mCamera changeCameraInputDeviceisFront:_cameraIsFront];
    if (_cameraIsFront) {
        [[AgoraManager shareManager] setVideoEncoderMirrorMode:AgoraVideoMirrorModeEnabled];
    } else {
        [[AgoraManager shareManager] setVideoEncoderMirrorMode:AgoraVideoMirrorModeDisabled];
    }
}

- (void)setLocalView:(UIImageView *)view {
    [view.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.videoView = view;
}

#pragma mark - FUCameraDelegate
-(void)didOutputVideoSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    
    CVPixelBufferRef pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) ;
    [FUUserDefault loadFilterWithPixelBuffer:pixelBuffer];
    [self transBufferToImage:pixelBuffer];
    
//    if (!_isChatLived) return;
    
    AgoraVideoFrame *videoFrame = [[AgoraVideoFrame alloc] init];
    videoFrame.format = 12;
    videoFrame.textureBuf = pixelBuffer;
    videoFrame.time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
    [[AgoraManager shareManager].rtcEngineKit pushExternalVideoFrame:videoFrame];
}

- (void)transBufferToImage:(CVImageBufferRef)imageBuffer {
    CIImage *ciImage = [CIImage imageWithCVPixelBuffer:imageBuffer];
    if (ciImage == nil) {
        return;
    }
    CGFloat imageWidth = CVPixelBufferGetWidth(imageBuffer);
    CGFloat imageHeight = CVPixelBufferGetHeight(imageBuffer);
    CGImageRef videoImage = [self.temporaryContext createCGImage:ciImage fromRect:CGRectMake(0, 0, imageWidth, imageHeight)];
    if (videoImage == nil) {
        CVPixelBufferRelease(imageBuffer);
        return;
    }
    UIImage *image = [[UIImage alloc] initWithCGImage:videoImage];
    CGImageRelease(videoImage);
    dispatch_async(dispatch_get_main_queue(), ^{
        self.videoView.image = image;
    });
}

#pragma mark - lazyloading
-(FUCamera *)mCamera {
    if (!_mCamera) {
        _mCamera = [[FUCamera alloc] init];
        _mCamera.delegate = self ;
        [_mCamera changeCameraInputDeviceisFront:YES];
    }
    return _mCamera ;
}

- (CIContext *)temporaryContext {
    if (!_temporaryContext) {
        _temporaryContext = [CIContext contextWithOptions:nil];
    }
    return _temporaryContext;
}

@end

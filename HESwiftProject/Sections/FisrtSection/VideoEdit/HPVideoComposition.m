//
//  HPVideoComposition.m
//  hapi
//
//  Created by HeMeng on 2020/3/24.
//  Copyright © 2020 youxi. All rights reserved.
//

#import "HPVideoComposition.h"
#import "HPOpenGLComposition.h"
#import <UIKit/UIKit.h>

@implementation HPVideoComposition
{
    BOOL                                _shouldCancelAllRequests;
    BOOL                                _renderContextDidChange;
    dispatch_queue_t                    _renderingQueue;
    dispatch_queue_t                    _renderContextQueue;
    AVVideoCompositionRenderContext*    _renderContext;
    CVPixelBufferRef                    _previousBuffer;
    CVPixelBufferRef                    _placeholderBuffer;
    NSMutableArray                      *_requestArr;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        _renderingQueue = dispatch_queue_create("loying.lin.LYVideoCompostion.renderQueue", DISPATCH_QUEUE_SERIAL);
        _renderContextQueue = dispatch_queue_create("loying.lin.LYVideoCompostion.renderContextQueue", DISPATCH_QUEUE_SERIAL);
        _previousBuffer = nil;
        _renderContextDidChange = NO;
        _placeholderBuffer = [self getPlaceholderPixelBuffer];
        _requestArr = @[].mutableCopy;
    }
    return self;
}

- (NSDictionary *)sourcePixelBufferAttributes {
    return @{ (NSString *)kCVPixelBufferPixelFormatTypeKey : [NSNumber numberWithUnsignedInt:kCVPixelFormatType_32BGRA],
              (NSString*)kCVPixelBufferOpenGLESCompatibilityKey : [NSNumber numberWithBool:YES]};
}

- (NSDictionary *)requiredPixelBufferAttributesForRenderContext {
    return @{ (NSString *)kCVPixelBufferPixelFormatTypeKey : [NSNumber numberWithUnsignedInt:kCVPixelFormatType_32BGRA],
              (NSString*)kCVPixelBufferOpenGLESCompatibilityKey : [NSNumber numberWithBool:YES]};
}

- (void)startVideoCompositionRequest:(AVAsynchronousVideoCompositionRequest *)request {
    NSLog(@"startVideoCompositionRequest, currentThread = %@",[NSThread currentThread]);
    [_requestArr addObject:request];
    @autoreleasepool {
        dispatch_async(_renderingQueue,^() {
            // Check if all pending requests have been cancelled
            if (_shouldCancelAllRequests) {
                [request finishCancelledRequest];
            } else {
                NSError *err = nil;
                // Get the next rendererd pixel buffer
                CVPixelBufferRef resultPixels = [self newRenderedPixelBufferForRequest:request error:&err];
                
                if (resultPixels) {
                    // The resulting pixelbuffer from OpenGL renderer is passed along to the request
                    [request finishWithComposedVideoFrame:resultPixels];
                    CFRelease(resultPixels);
                } else {
                    [request finishWithError:err];
                }
                [_requestArr removeObject:request];
            }
        });
    }
}

- (void)renderContextChanged:(AVVideoCompositionRenderContext *)newRenderContext {
    NSLog(@"renderContextChanged");
    dispatch_sync(_renderContextQueue, ^() {
        _renderContext = newRenderContext;
        _renderContextDidChange = YES;
    });
}

- (void)cancelAllPendingVideoCompositionRequests
{
    // pending requests will call finishCancelledRequest, those already rendering will call finishWithComposedVideoFrame
    _shouldCancelAllRequests = YES;
    NSLog(@"cancelAllPendingVideoCompositionRequests");
    dispatch_barrier_async(_renderingQueue, ^() {
        // start accepting requests again
        _shouldCancelAllRequests = NO;
    });
}



- (CVPixelBufferRef)newRenderedPixelBufferForRequest:(AVAsynchronousVideoCompositionRequest *)request error:(NSError **)errOut
{
    CVPixelBufferRef destBufferRef = [_renderContext newPixelBuffer];
    if (request.sourceTrackIDs.count > 0)
    {
        // 视频混合的处理，根据trackIDs处理视频混合
        CVPixelBufferRef videoBufferRef = _placeholderBuffer;
        CVPixelBufferRef secondVideoBufferRef = _placeholderBuffer;
        CVPixelBufferRef thirdVideoBufferRef = _placeholderBuffer;
        CVPixelBufferRef fourthVideoBufferRef = _placeholderBuffer;
        for (int i = 0; i < request.sourceTrackIDs.count; i++) {
            CVPixelBufferRef pixelBuffer = [request sourceFrameByTrackID:[[request.sourceTrackIDs objectAtIndex:i] intValue]];
            int trackID = [[request.sourceTrackIDs objectAtIndex:i] intValue];
            if (trackID == 1) {//left top
                videoBufferRef = pixelBuffer;
            } else if (trackID == 2) {//right top
                secondVideoBufferRef = pixelBuffer;
            } else if (trackID == 3) {//left bottom
                thirdVideoBufferRef = pixelBuffer;
            } else if (trackID == 4) {//right bottom
                fourthVideoBufferRef = pixelBuffer;
            }
        }
        [[HPOpenGLComposition shareInstance] prepareToDrawWith:videoBufferRef secondBuffer:secondVideoBufferRef thirdBuffer:thirdVideoBufferRef fourthBuffer:fourthVideoBufferRef andDestination:destBufferRef];
    }
    return destBufferRef;
}

- (CVPixelBufferRef)getPlaceholderPixelBuffer {
    CVPixelBufferRef pixelBuffer = NULL;
    UIImage *image = [UIImage imageNamed:@"VideoEditPlaceholder.png"];
    CGRect renderBounds = CGRectMake(0, 0, 720, 1280);
    NSDictionary *pixelBufferOptions = @{(NSString *)kCVPixelBufferCGImageCompatibilityKey: @YES, (NSString *)kCVPixelBufferCGBitmapContextCompatibilityKey: @YES, (NSString*) kCVPixelBufferOpenGLESCompatibilityKey: @YES, (NSString *)kCVPixelBufferIOSurfacePropertiesKey: @{}};
    CVPixelBufferCreate(kCFAllocatorDefault,
                        720, 1280, kCVPixelFormatType_32BGRA,
                        (__bridge CFDictionaryRef)pixelBufferOptions, &pixelBuffer);
    
    CVPixelBufferLockBaseAddress(pixelBuffer, 0);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(CVPixelBufferGetBaseAddress(pixelBuffer), CVPixelBufferGetWidth(pixelBuffer), CVPixelBufferGetHeight(pixelBuffer), 8, CVPixelBufferGetBytesPerRow(pixelBuffer), colorSpace, (CGBitmapInfo)kCGBitmapByteOrder32Little | kCGImageAlphaPremultipliedFirst);
    CGContextDrawImage(context, renderBounds, image.CGImage);
    
    CGContextRelease(context);
    CGColorSpaceRelease(colorSpace);
    CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
    return pixelBuffer;
}

@end

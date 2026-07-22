//
//  HPOpenGLComposition.h
//  hapi
//
//  Created by HeMeng on 2020/3/24.
//  Copyright © 2020 youxi. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface HPOpenGLComposition : NSObject
+ (instancetype)shareInstance;

- (void)prepareToDraw:(CVPixelBufferRef)videoPixelBuffer andDestination:(CVPixelBufferRef)destPixelBuffer;

- (void)prepareToDrawDoubleVideo:(CVPixelBufferRef)firstPixelBuffer secondBuffer:(CVPixelBufferRef)secondPixelBuffer andDestination:(CVPixelBufferRef)destPixelBuffer;

- (void)prepareToDrawWith:(CVPixelBufferRef)firstPixelBuffer secondBuffer:(CVPixelBufferRef)secondPixelBuffer thirdBuffer:(CVPixelBufferRef)thirdPixelBuffer fourthBuffer:(CVPixelBufferRef)fourthPixelBuffer andDestination:(CVPixelBufferRef)destPixelBuffer;
@end

NS_ASSUME_NONNULL_END

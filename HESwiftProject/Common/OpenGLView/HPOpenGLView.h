//
//  HPOpenGLView.h
//  hapi
//
//  Created by HeMeng on 2020/3/6.
//  Copyright © 2020 youxi. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <OpenGLES/ES2/gl.h>
#import <OpenGLES/ES2/glext.h>

NS_ASSUME_NONNULL_BEGIN

@interface HPOpenGLView : UIView
@property (nonatomic , assign) BOOL isFullYUVRange;

- (void)setupGL;

///YUV格式的pixelBuffer
- (void)displayPixelBuffer:(CVPixelBufferRef)pixelBuffer;
@end

NS_ASSUME_NONNULL_END

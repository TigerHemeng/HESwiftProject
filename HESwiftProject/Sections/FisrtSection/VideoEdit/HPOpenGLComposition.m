//
//  HPOpenGLComposition.m
//  hapi
//
//  Created by HeMeng on 2020/3/24.
//  Copyright © 2020 youxi. All rights reserved.
//

#import "HPOpenGLComposition.h"
#import <GLKit/GLKit.h>
#import <OpenGLES/ES2/glext.h>

static const GLfloat firstVertices[] =
{
    -1, 0.2, 0.0, 0.0, 0.0,  // 左下
    0, 0.2, 0.0, 1.0, 0.0,  // 右下
    -1, 1, 0.0, 0.0, 1.0,  // 左上
    
    0, 0.2, 0.0, 1.0, 0.0, //右下
    -1, 1, 0.0, 0.0, 1.0, //左上
    0, 1, 0.0, 1.0, 1.0 //右上
};

static const GLfloat secondVertices[] =
{
    0, 0.2, 0.0, 0.0, 0.0,  // 左下
    1, 0.2, 0.0, 1.0, 0.0,  // 右下
    0, 1, 0.0, 0.0, 1.0,  // 左上
    
    1, 0.2, 0.0, 1.0, 0.0, //右下
    0, 1, 0.0, 0.0, 1.0, //左上
    1, 1, 0.0, 1.0, 1.0 //右上
};

static const GLfloat thirdVertices[] =
{
    -1, -1, 0.0, 0.0, 0.0,  // 左下
    0, -1, 0.0, 1.0, 0.0,  // 右下
    -1, -0.2, 0.0, 0.0, 1.0,  // 左上
    
    0, -1, 0.0, 1.0, 0.0, //右下
    -1, -0.2, 0.0, 0.0, 1.0, //左上
    0,  -0.2, 0.0,1.0, 1.0 //右上
};

static const GLfloat fourthVertices[] =
{
    0, -1, 0.0,0.0, 0.0,  // 左下
    1, -1, 0.0,1.0, 0.0,  // 右下
    0, -0.2, 0.0,0.0, 1.0,  // 左上
    
    1, -1, 0.0,1.0, 0.0, //右下
    0, -0.2, 0.0,0.0, 1.0, //左上
    1, -0.2, 0.0,1.0, 1.0 //右上
};

@interface HPOpenGLComposition () {
    GLKBaseEffect *_baseEffect;
    CVOpenGLESTextureRef _firstTextureRef;
    CVOpenGLESTextureRef _secondTextureRef;
    CVOpenGLESTextureRef _thirdTextureRef;
    CVOpenGLESTextureRef _fourthTextureRef;
    CVOpenGLESTextureRef _destTextureRef;
    CVOpenGLESTextureCacheRef _videoTextureCache;
    EAGLContext *_context;
    GLuint _frameBufferId;
}

@end

@implementation HPOpenGLComposition

+ (instancetype)shareInstance {
    static HPOpenGLComposition *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[HPOpenGLComposition alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self commonInit];
    }
    return self;
}

- (void)commonInit {
    _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES2];
    [EAGLContext setCurrentContext:_context];
    glGenFramebuffers(1, &_frameBufferId);
    glBindFramebuffer(GL_FRAMEBUFFER, _frameBufferId);
    _baseEffect = [[GLKBaseEffect alloc] init];
    CVOpenGLESTextureCacheCreate(kCFAllocatorDefault, NULL, _context, NULL, &_videoTextureCache);
}

- (void)prepareToDrawWith:(CVPixelBufferRef)firstPixelBuffer secondBuffer:(CVPixelBufferRef)secondPixelBuffer thirdBuffer:(CVPixelBufferRef)thirdPixelBuffer fourthBuffer:(CVPixelBufferRef)fourthPixelBuffer andDestination:(CVPixelBufferRef)destPixelBuffer {
    //准备绘制相关
    if ([EAGLContext currentContext] != _context) {
        [EAGLContext setCurrentContext:_context];
    }
    glBindFramebuffer(GL_FRAMEBUFFER, _frameBufferId);
    [self cleanUpTextures];
    glViewport(0, 0, (GLsizei)CVPixelBufferGetWidth(destPixelBuffer), (GLsizei)CVPixelBufferGetHeight(destPixelBuffer));
    
    BOOL isSuccess = NO;
    do {
        CVReturn ret;
        
        //配置渲染目标
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, destPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(destPixelBuffer), (int)CVPixelBufferGetHeight(destPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_destTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, CVOpenGLESTextureGetTarget(_destTextureRef), CVOpenGLESTextureGetName(_destTextureRef), 0);
        if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) {
            NSLog(@"Error at glFramebufferTexture2D");
            break;
        }
        
        //上传图像1
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, firstPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(firstPixelBuffer), (int)CVPixelBufferGetHeight(firstPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_firstTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_firstTextureRef), CVOpenGLESTextureGetName(_firstTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_firstTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_firstTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, firstVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, firstVertices + 3);
        [_baseEffect prepareToDraw];
        glClearColor(0.0, 0.0, 0.0, 1.0);
        glClear(GL_COLOR_BUFFER_BIT);
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        //上传图像2
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, secondPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(secondPixelBuffer), (int)CVPixelBufferGetHeight(secondPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_secondTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_secondTextureRef), CVOpenGLESTextureGetName(_secondTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_secondTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_secondTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, secondVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, secondVertices + 3);
        [_baseEffect prepareToDraw];
//        glClearColor(0.0, 0.0, 0.0, 1.0);
//        glClear(GL_COLOR_BUFFER_BIT);
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        //上传图像3
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, thirdPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(thirdPixelBuffer), (int)CVPixelBufferGetHeight(thirdPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_thirdTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_thirdTextureRef), CVOpenGLESTextureGetName(_thirdTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_thirdTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_thirdTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, thirdVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, thirdVertices + 3);
        [_baseEffect prepareToDraw];
//        glClearColor(0.0, 0.0, 0.0, 1.0);
//        glClear(GL_COLOR_BUFFER_BIT);
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        //上传图像4
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, fourthPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(fourthPixelBuffer), (int)CVPixelBufferGetHeight(fourthPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_fourthTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_fourthTextureRef), CVOpenGLESTextureGetName(_fourthTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_fourthTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_fourthTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, fourthVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, fourthVertices + 3);
        [_baseEffect prepareToDraw];
        
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        
        isSuccess = YES;
    } while (NO);
    
    if (!isSuccess) {
        NSLog(@"render is fail");
    }
}

- (void)cleanUpTextures {
    if (_firstTextureRef) {
        CFRelease(_firstTextureRef);
        _firstTextureRef = NULL;
    }
    if (_secondTextureRef) {
        CFRelease(_secondTextureRef);
        _secondTextureRef = NULL;
    }
    if (_thirdTextureRef) {
        CFRelease(_thirdTextureRef);
        _thirdTextureRef = NULL;
    }
    if (_fourthTextureRef) {
        CFRelease(_fourthTextureRef);
        _fourthTextureRef = NULL;
    }
    
    if (_destTextureRef) {
        CFRelease(_destTextureRef);
        _destTextureRef = NULL;
    }
    
    CVOpenGLESTextureCacheFlush(_videoTextureCache, 0);
}


static const GLfloat tempfirstVertices[] =
{
    0, -1, 0.0, 0.0, 0.0,  // 左下
    1, -1, 0.0,1.0, 0.0,  // 右下
    0, 1, 0.0,0.0, 1.0,  // 左上
    
    1, -1, 0.0,1.0, 0.0, //右下
    0,  1, 0.0,0.0, 1.0, //左上
    1,  1, 0.0,1.0, 1.0 //右上
};


static const GLfloat tempsecondVertices[] =
{
    -1, -1, 0.0,0.0, 0.0,  // 左下
    0, -1, 0.0,1.0, 0.0,  // 右下
    -1, 1, 0.0,0.0, 1.0,  // 左上
    
    0, -1, 0.0,1.0, 0.0, //右下
    -1,  1, 0.0,0.0, 1.0, //左上
    0,  1, 0.0,1.0, 1.0 //右上
};
- (void)prepareToDrawDoubleVideo:(CVPixelBufferRef)firstPixelBuffer secondBuffer:(CVPixelBufferRef)secondPixelBuffer andDestination:(CVPixelBufferRef)destPixelBuffer {
    
    //准备绘制相关
    if ([EAGLContext currentContext] != _context) {
        [EAGLContext setCurrentContext:_context];
    }
    glBindFramebuffer(GL_FRAMEBUFFER, _frameBufferId);
    [self cleanUpTextures];
    glViewport(0, 0, (GLsizei)CVPixelBufferGetWidth(destPixelBuffer), (GLsizei)CVPixelBufferGetHeight(destPixelBuffer));
    
    BOOL isSuccess = NO;
    do {
        CVReturn ret;
        
        //配置渲染目标
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, destPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(destPixelBuffer), (int)CVPixelBufferGetHeight(destPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_destTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, CVOpenGLESTextureGetTarget(_destTextureRef), CVOpenGLESTextureGetName(_destTextureRef), 0);
        if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) {
            NSLog(@"Error at glFramebufferTexture2D");
            break;
        }
        
        //上传图像1
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, firstPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(firstPixelBuffer), (int)CVPixelBufferGetHeight(firstPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_firstTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_firstTextureRef), CVOpenGLESTextureGetName(_firstTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_firstTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_firstTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, tempfirstVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, tempfirstVertices + 3);
        [_baseEffect prepareToDraw];
        glClearColor(0.0, 0.0, 0.0, 1.0);
        glClear(GL_COLOR_BUFFER_BIT);
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        //上传图像2
        ret = CVOpenGLESTextureCacheCreateTextureFromImage(kCFAllocatorDefault, _videoTextureCache, secondPixelBuffer, NULL, GL_TEXTURE_2D, GL_RGBA, (int)CVPixelBufferGetWidth(secondPixelBuffer), (int)CVPixelBufferGetHeight(secondPixelBuffer), GL_BGRA, GL_UNSIGNED_BYTE, 0, &_secondTextureRef);
        if (ret) {
            NSLog(@"Error at CVOpenGLESTextureCacheCreateTextureFromImage %d", ret);
            break;
        }
        glBindTexture(CVOpenGLESTextureGetTarget(_secondTextureRef), CVOpenGLESTextureGetName(_secondTextureRef));
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        _baseEffect.texture2d0.name = CVOpenGLESTextureGetName(_secondTextureRef);
        _baseEffect.texture2d0.target = CVOpenGLESTextureGetTarget(_secondTextureRef);
        glEnableVertexAttribArray(GLKVertexAttribPosition);
        glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, tempsecondVertices);
        glEnableVertexAttribArray(GLKVertexAttribTexCoord0);
        glVertexAttribPointer(GLKVertexAttribTexCoord0, 2, GL_FLOAT, GL_FALSE, sizeof(GLfloat) * 5, tempsecondVertices + 3);
        [_baseEffect prepareToDraw];
//        glClearColor(0.0, 0.0, 0.0, 1.0);
//        glClear(GL_COLOR_BUFFER_BIT);
        glDrawArrays(GL_TRIANGLES, 0, 6);// 6个顶点，2个三角形
        
        
        isSuccess = YES;
    } while (NO);
    
    if (!isSuccess) {
        NSLog(@"render is fail");
    }
}

@end

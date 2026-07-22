//
//  CustomURLProtocol.m
//  OCTemplate
//
//  Created by 何猛 on 2018/3/7.
//  Copyright © 2018年 HeMeng. All rights reserved.
//

#import "CustomURLProtocol.h"
#import <YYKit/YYCache.h>
#include <objc/runtime.h>
#import <YYKit.h>

@implementation GLWebViewCacheModel

- (id)initWithDict:(NSDictionary *)dict {
    self = [self init];
    for (NSString *key in [dict keyEnumerator]) {
        id obj = [dict objectForKey:key];
        if ([key isEqualToString:@"response"]) {
            _response = obj;
        } else if ([key isEqualToString:@"data"]) {
            _data = obj;
        }
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super init]) {
        unsigned int outCount;
        Ivar * ivars = class_copyIvarList([self class], &outCount);
        for (int i = 0; i < outCount; i ++) {
            Ivar ivar = ivars[i];
            NSString * key = [NSString stringWithUTF8String:ivar_getName(ivar)];
            [self setValue:[aDecoder decodeObjectForKey:key] forKey:key];
        }
        free(ivars);
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    unsigned int outCount;
    Ivar * ivars = class_copyIvarList([self class], &outCount);
    for (int i = 0; i < outCount; i ++) {
        Ivar ivar = ivars[i];
        NSString * key = [NSString stringWithUTF8String:ivar_getName(ivar)];
        [aCoder encodeObject:[self valueForKey:key] forKey:key];
    }
    free(ivars);
}

@end



static NSArray *HECachingSupportedExtensiones;
static NSString *const URLProtocolHandledKey = @"URLProtocolHandledKey";
//static BOOL const IsUseYYCache = YES;

@interface CustomURLProtocol ()<NSURLConnectionDataDelegate,NSURLConnectionDelegate>
@property (nonatomic, strong) NSURLConnection *connection;
@property (nonatomic, strong) NSURLResponse *tempResponse;
@property (nonatomic, strong) NSMutableData *tempData;
@end

//该继承自NSURLProtocol的自定义类可拦截所有网络请求，从而进行 网络重定向、缓存等操作
/*
 // **********让 WKWebView 支持 NSURLProtocol***********
 Class class = NSClassFromString(@"WKBrowsingContextController");
 SEL sel = NSSelectorFromString(@"registerSchemeForCustomProtocol:");
 if ([(id)class respondsToSelector:sel]) {
 //注册http(s)scheme，把http和https请求交给NSURLProtocol处理。注意：但是NSURLProtocol拦截到WKWebView上的请求没有参数
 [(id)class performSelector:sel withObject:@"http"];
 [(id)class performSelector:sel withObject:@"https"];
 }
 */
@implementation CustomURLProtocol

//这个方法会在 第一次初始化这个类之前 被调用，我们用它来初始化静态变量
+ (void)initialize {
    if (self == [CustomURLProtocol class]) {
//        HECachingSupportedExtensiones = @[@"png", @"PNG", @"jpg", @"JPG", @"jpeg", @"gif", @"GIF", @"js", @"css"];
        HECachingSupportedExtensiones = @[@"js", @"css"];
    }
}

//这个方法主要是说明你是否打算处理对应的request，如果不打算处理，返回NO，URL Loading System会使用系统默认的行为去处理；如果打算处理，返回YES，然后你就需要处理该请求的所有东西，包括获取请求数据并返回给 URL Loading System。
+ (BOOL)canInitWithRequest:(NSURLRequest *)request {
//    NSLog(@"extension = %@",request.URL.pathExtension);
    //目前只拦截需要缓存的请求
    NSLog(@"CustomURLProtocol111 absoluteString = %@",request.URL.absoluteString);
    if ([request.HTTPMethod isEqualToString:@"GET"] && [HECachingSupportedExtensiones containsObject:request.URL.pathExtension]) {
        NSString *scheme = request.URL.scheme;
        //只处理http和https请求
        if ([scheme caseInsensitiveCompare:@"http"] == NSOrderedSame || [scheme caseInsensitiveCompare:@"https"] == NSOrderedSame) {
            //看看是否已经处理过了，防止无限循环
            if (![NSURLProtocol propertyForKey:URLProtocolHandledKey inRequest:request] && ([request.URL.absoluteString containsString:@"css/mobile_style.css"] || [request.URL.absoluteString containsString:@"js/lib/jquery/jquery-1.10.2.min.js"] || [request.URL.absoluteString containsString:@"js/init/m_init.js"] || [request.URL.absoluteString containsString:@"js/init/cat.js"])) {
                NSLog(@"CustomURLProtocol absoluteString = %@",request.URL.absoluteString);
                return YES;
            }
        }
    }
    
    return NO;
}

//通常该方法你可以简单的直接返回request，但也可以在这里修改request，比如添加header，修改host等，并返回一个新的request，这是一个抽象方法，子类必须实现
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request {
//    return [self redirectHostInRequset:[request mutableCopy]];
    return request;
}

//主要判断两个request是否相同，如果相同的话可以使用缓存数据，通常只需要调用父类的实现
+ (BOOL)requestIsCacheEquivalent:(NSURLRequest *)a toRequest:(NSURLRequest *)b {
    return [super requestIsCacheEquivalent:a toRequest:b];
}

- (void)startLoading {
    //判断是否有缓存，有则直接使用缓存
    BOOL isUserCache = [self useCachedDataLoading];
    
//    if (!isUserCache) {
//        //没有缓存则请求
//        NSMutableURLRequest *mutRequest = [self.request mutableCopy];
//        [NSURLProtocol setProperty:@YES forKey:URLProtocolHandledKey inRequest:mutRequest];
//        self.connection = [[NSURLConnection alloc] initWithRequest:mutRequest delegate:self];
//    }
}

- (void)stopLoading {
    [self.connection cancel];
}

#pragma mark - NSURLConnectionDataDelegate & NSURLConnectionDelegate
- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response {
    [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
    
    self.tempResponse = response;
}

- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data {
    [self.client URLProtocol:self didLoadData:data];
    
    if (!_tempData) {
        self.tempData = [[NSMutableData alloc] init];
    }
    [_tempData appendData:data];
}

//- (NSCachedURLResponse *)connection:(NSURLConnection *)connection willCacheResponse:(NSCachedURLResponse *)cachedResponse {
//    [self.client URLProtocol:self cachedResponseIsValid:cachedResponse];
//    return cachedResponse;
//}

- (void)connectionDidFinishLoading:(NSURLConnection *)connection {
    [self.client URLProtocolDidFinishLoading:self];
    [self cacheData];
}

- (void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error {
    [self.client URLProtocol:self didFailWithError:error];
}

#pragma mark - Private
+ (NSMutableURLRequest *)redirectHostInRequset:(NSMutableURLRequest *)request {
    if (request.URL.host.length == 0) {
        return request;
    }
    
    NSString *originUrlString = request.URL.absoluteString;
    NSString *originHostString = request.URL.host;
    NSRange hostRange = [originUrlString rangeOfString:originHostString];
    if (hostRange.location == NSNotFound) {
        return request;
    }
    
    //定向到bing搜索主页
    NSString *ip = @"cn.bing.com";
    // 替换host
    NSString *urlString = [originUrlString stringByReplacingCharactersInRange:hostRange withString:ip];
    request.URL = [[NSURL alloc] initWithString:urlString];
    
    return request;
}

- (BOOL)useCachedDataLoading {
    NSString *key = self.request.URL.absoluteString.md5String;
    NSString *dataPath = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.txt",key]];
    
//    if ([[NSFileManager defaultManager] fileExistsAtPath:dataPath]) {
//        NSData *modelData = [NSData dataWithContentsOfFile:dataPath];
//        GLWebViewCacheModel *singleResourceModel = [NSKeyedUnarchiver unarchiveObjectWithData:modelData];
//        if (singleResourceModel) {
//            NSMutableData *data = singleResourceModel.data;
//            NSURLResponse *response = singleResourceModel.response;
    
            NSMutableData *data;
            NSURLResponse *response;
            if ([self.request.URL.absoluteString containsString:@"css/mobile_style.css"]) {
                response = [[NSURLResponse alloc] initWithURL:[NSURL URLWithString:@"https://gcdn.zkh666.com/gamely/sysv76/css/mobile_style.css?v=20190411"] MIMEType:@"text/html" expectedContentLength:1000 textEncodingName:@"UTF-8"];
                NSString *jsonPath = [[NSBundle mainBundle] pathForResource:@"mobile_style" ofType:@"css"];
                data = [NSMutableData dataWithContentsOfFile:jsonPath];
            } else if ([self.request.URL.absoluteString containsString:@"lib/jquery/jquery-1.10.2.min.js"]) {
                response = [[NSURLResponse alloc] initWithURL:[NSURL URLWithString:@"https://gcdn.zkh666.com/gamely/sysv76/js/lib/jquery/jquery-1.10.2.min.js"] MIMEType:@"text/html" expectedContentLength:1000 textEncodingName:@"UTF-8"];
                NSString *jsonPath = [[NSBundle mainBundle] pathForResource:@"jquery-1.10.2.min" ofType:@"js"];
                data = [NSMutableData dataWithContentsOfFile:jsonPath];
            } else if ([self.request.URL.absoluteString containsString:@"js/init/m_init.js"]) {
                response = [[NSURLResponse alloc] initWithURL:[NSURL URLWithString:@"https://gcdn.zkh666.com/gamely/sysv76/js/init/m_init.js"] MIMEType:@"text/html" expectedContentLength:1000 textEncodingName:@"UTF-8"];
                NSString *jsonPath = [[NSBundle mainBundle] pathForResource:@"m_init" ofType:@"js"];
                data = [NSMutableData dataWithContentsOfFile:jsonPath];
            } else {
                response = [[NSURLResponse alloc] initWithURL:[NSURL URLWithString:@"https://gcdn.zkh666.com/gamely/sysv76/js/init/cat.js?v=5"] MIMEType:@"text/html" expectedContentLength:1000 textEncodingName:@"UTF-8"];
                NSString *jsonPath = [[NSBundle mainBundle] pathForResource:@"cat" ofType:@"js"];
                data = [NSMutableData dataWithContentsOfFile:jsonPath];
            }
            
            [self.client URLProtocol:self didReceiveResponse:response cacheStoragePolicy:NSURLCacheStorageNotAllowed];
            [self.client URLProtocol:self didLoadData:data];
            [self.client URLProtocolDidFinishLoading:self];
            NSLog(@"CustomURLProtocol 使用了缓存啊 ");
            //使用完存入内存缓存
            return YES;
//        }
//    }
//    return NO;
}

- (void)cacheData {
    NSString *key = self.request.URL.absoluteString.md5String;
    NSString *dataPath = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.txt",key]];
    GLWebViewCacheModel *model = [[GLWebViewCacheModel alloc] initWithDict:@{@"response": _tempResponse, @"data": _tempData}];
    NSData *modelData = [NSKeyedArchiver archivedDataWithRootObject:model];
    
    BOOL isWriteData = [modelData writeToFile:dataPath atomically:YES];
    NSLog(@"CustomURLProtocol isWriteData = %d",isWriteData);
}

@end

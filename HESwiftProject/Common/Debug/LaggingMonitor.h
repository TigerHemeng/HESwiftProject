//
//  LaggingMonitor.h
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/18.
//  Copyright © 2024 hemeng. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface LaggingMonitor : NSObject
+ (LaggingMonitor *)sharedInstance;
// 开始监听
- (void)startMonitor;
@end

NS_ASSUME_NONNULL_END

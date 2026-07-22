//
//  HESystemUtils.h
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/20.
//  Copyright © 2020 hemeng. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HESystemUtils : NSObject

/**
 获取当前进程使用的内存
 @return 返回值单位是MB
 */
+ (double)getCurrentProcessUsedMemory;

/**
 获取当前设备还可使用的运行内存
 @return 返回值单位是MB
 */
+ (double)getDeviceAvailableMemory;

/**
 获取手机剩余存储空间
 @return 返回值单位是MB
 */
+ (double)freeDiskSpaceInBytes;

/**
 获取当前App的CPU使用占比，据说是腾讯GT
 @return  e.g. 98 (表示占比98%)
 */
+ (float)cpuUsage;

///获取进程启动的时间点，单位ms
+ (NSTimeInterval)processStartTime;


///获取设备型号 e.g. iPhone 8 Plus
+ (NSString *)getMachineModelName;




+ (UIImage *)getPartImageWithOrigin:(UIImage *)originImage rect:(CGRect)rect;

@end

NS_ASSUME_NONNULL_END

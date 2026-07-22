//
//  HESystemUtils.m
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/20.
//  Copyright © 2020 hemeng. All rights reserved.
//

#import "HESystemUtils.h"
#import <mach/mach.h>//获取系统内存相关
#import <sys/sysctl.h>//获取进程的相关信息
#include <sys/utsname.h>//获取系统型号
#include <sys/mount.h>//获取设备剩余空间


@implementation HESystemUtils

+ (double)getCurrentProcessUsedMemory {
    int64_t memoryUsageInByte = 0;
    task_vm_info_data_t vmInfo;
    mach_msg_type_number_t count = TASK_VM_INFO_COUNT;
    kern_return_t kernelReturn = task_info(mach_task_self(), TASK_VM_INFO, (task_info_t) &vmInfo, &count);
    if (kernelReturn == KERN_SUCCESS) {
        memoryUsageInByte = (int64_t) vmInfo.phys_footprint;
        double memoryUsageInMB = memoryUsageInByte / 1024.0 / 1024.0;
        return memoryUsageInMB;
    } else {
//        NSLog(@"Error with task_info(): %s", mach_error_string(kernelReturn));
        return 0;
    }
}

+ (double)getDeviceAvailableMemory {
    vm_statistics64_data_t vmStats;
    mach_msg_type_number_t infoCount = HOST_VM_INFO_COUNT;
    kern_return_t kernReturn = host_statistics(mach_host_self(),
                                               HOST_VM_INFO,
                                               (host_info_t)&vmStats,
                                               &infoCount);
    
    if (kernReturn != KERN_SUCCESS) {
        return -1;
    }
    
    return vm_page_size * (vmStats.free_count + vmStats.inactive_count) / 1024.0 / 1024.0;
}

+ (double)freeDiskSpaceInBytes {
    struct statfs buf;
    unsigned long long freeSpace = -1;
    if (statfs("/var", &buf) >= 0) {
        freeSpace = (unsigned long long)(buf.f_bsize * buf.f_bavail);
    }
    return freeSpace/1024.0/1024.0;
}

+ (float)cpuUsage {
    kern_return_t           kr;
    
    thread_array_t          thread_list;
    
    mach_msg_type_number_t  thread_count;
    
    thread_info_data_t      thinfo;
    
    mach_msg_type_number_t  thread_info_count;
    
    thread_basic_info_t     basic_info_th;
    
    
    
    kr = task_threads(mach_task_self(), &thread_list, &thread_count);
    
    if (kr != KERN_SUCCESS) {
    
        return -1;
    
    }
    float  cpu_usage = 0;
      
    for (int i = 0; i < thread_count; i++)
    {
        thread_info_count = THREAD_INFO_MAX;
        kr = thread_info(thread_list[i], THREAD_BASIC_INFO,(thread_info_t)thinfo, &thread_info_count);
        if (kr != KERN_SUCCESS) {
            return -1;
        }
        
        basic_info_th = (thread_basic_info_t)thinfo;

        if (!(basic_info_th->flags & TH_FLAGS_IDLE))
        {
            cpu_usage += basic_info_th->cpu_usage;
        }
    }
    cpu_usage = cpu_usage / (float)TH_USAGE_SCALE * 100.0;
    
    vm_deallocate(mach_task_self(), (vm_offset_t)thread_list, thread_count * sizeof(thread_t));
    
    return cpu_usage;
}

+ (NSTimeInterval)processStartTime {
    struct kinfo_proc kProcInfo;
    if ([self processInfoForPID:[[NSProcessInfo processInfo] processIdentifier] procInfo:&kProcInfo]) {
        return kProcInfo.kp_proc.p_un.__p_starttime.tv_sec * 1000.0 + kProcInfo.kp_proc.p_un.__p_starttime.tv_usec / 1000.0;
    } else {
        NSAssert(NO, @"无法取得进程的信息");
        return 0;
    }
}

+ (BOOL)processInfoForPID:(int)pid procInfo:(struct kinfo_proc*)procInfo {
    int cmd[4] = {CTL_KERN, KERN_PROC, KERN_PROC_PID, pid};
    size_t size = sizeof(*procInfo);
    return sysctl(cmd, sizeof(cmd)/sizeof(*cmd), procInfo, &size, NULL, 0) == 0;
}


#pragma mark - ModelName
+ (NSString *)getMachineModelName {
    static dispatch_once_t once;
    static NSString *name;
    dispatch_once(&once, ^{
        NSString *model = [self getMachineName];
        if (!model) return;
        NSDictionary *dic = @{
                              @"Watch1,1" : @"Apple Watch 38mm",
                              @"Watch1,2" : @"Apple Watch 42mm",
                              @"Watch2,3" : @"Apple Watch Series 2 38mm",
                              @"Watch2,4" : @"Apple Watch Series 2 42mm",
                              @"Watch2,6" : @"Apple Watch Series 1 38mm",
                              @"Watch1,7" : @"Apple Watch Series 1 42mm",
                              
                              @"iPod1,1" : @"iPod touch 1",
                              @"iPod2,1" : @"iPod touch 2",
                              @"iPod3,1" : @"iPod touch 3",
                              @"iPod4,1" : @"iPod touch 4",
                              @"iPod5,1" : @"iPod touch 5",
                              @"iPod7,1" : @"iPod touch 6",
                              
                              @"iPhone1,1" : @"iPhone 1G",
                              @"iPhone1,2" : @"iPhone 3G",
                              @"iPhone2,1" : @"iPhone 3GS",
                              @"iPhone3,1" : @"iPhone 4 (GSM)",
                              @"iPhone3,2" : @"iPhone 4",
                              @"iPhone3,3" : @"iPhone 4 (CDMA)",
                              @"iPhone4,1" : @"iPhone 4S",
                              @"iPhone5,1" : @"iPhone 5",
                              @"iPhone5,2" : @"iPhone 5",
                              @"iPhone5,3" : @"iPhone 5c",
                              @"iPhone5,4" : @"iPhone 5c",
                              @"iPhone6,1" : @"iPhone 5s",
                              @"iPhone6,2" : @"iPhone 5s",
                              @"iPhone7,1" : @"iPhone 6 Plus",
                              @"iPhone7,2" : @"iPhone 6",
                              @"iPhone8,1" : @"iPhone 6s",
                              @"iPhone8,2" : @"iPhone 6s Plus",
                              @"iPhone8,4" : @"iPhone SE",
                              @"iPhone9,1" : @"iPhone 7",
                              @"iPhone9,2" : @"iPhone 7 Plus",
                              @"iPhone9,3" : @"iPhone 7",
                              @"iPhone9,4" : @"iPhone 7 Plus",
                              @"iPhone10,1" : @"iPhone 8",
                              @"iPhone10,2" : @"iPhone 8 Plus",
                              @"iPhone10,3" : @"iPhone X",
                              @"iPhone10,4" : @"iPhone 8",
                              @"iPhone10,5" : @"iPhone 8 Plus",
                              @"iPhone10,6" : @"iPhone X",
                              @"iPhone11,2" : @"iPhone XS",
                              @"iPhone11,4" : @"iPhone XS Max",
                              @"iPhone11,6" : @"iPhone XS Max",
                              @"iPhone11,8" : @"iPhone XR",
                              @"iPhone12,1" : @"iPhone 11",
                              @"iPhone12,3" : @"iPhone 11 Pro",
                              @"iPhone12,5" : @"iPhone 11 Pro Max",
                              @"iPhone12,8" : @"iPhone SE 2nd",
                              @"iPhone13,1" : @"iPhone 12 mini",
                              @"iPhone13,2" : @"iPhone 12",
                              @"iPhone13,3" : @"iPhone 12 Pro",
                              @"iPhone13,4" : @"iPhone 12 Pro Max",

                              
                              @"iPad1,1" : @"iPad 1",
                              @"iPad2,1" : @"iPad 2 (WiFi)",
                              @"iPad2,2" : @"iPad 2 (GSM)",
                              @"iPad2,3" : @"iPad 2 (CDMA)",
                              @"iPad2,4" : @"iPad 2",
                              @"iPad2,5" : @"iPad mini 1",
                              @"iPad2,6" : @"iPad mini 1",
                              @"iPad2,7" : @"iPad mini 1",
                              @"iPad3,1" : @"iPad 3 (WiFi)",
                              @"iPad3,2" : @"iPad 3 (4G)",
                              @"iPad3,3" : @"iPad 3 (4G)",
                              @"iPad3,4" : @"iPad 4",
                              @"iPad3,5" : @"iPad 4",
                              @"iPad3,6" : @"iPad 4",
                              @"iPad4,1" : @"iPad Air",
                              @"iPad4,2" : @"iPad Air",
                              @"iPad4,3" : @"iPad Air",
                              @"iPad4,4" : @"iPad mini 2",
                              @"iPad4,5" : @"iPad mini 2",
                              @"iPad4,6" : @"iPad mini 2",
                              @"iPad4,7" : @"iPad mini 3",
                              @"iPad4,8" : @"iPad mini 3",
                              @"iPad4,9" : @"iPad mini 3",
                              @"iPad5,1" : @"iPad mini 4",
                              @"iPad5,2" : @"iPad mini 4",
                              @"iPad5,3" : @"iPad Air 2",
                              @"iPad5,4" : @"iPad Air 2",
                              @"iPad6,3" : @"iPad Pro (9.7 inch)", //ttt
                              @"iPad6,4" : @"iPad Pro (9.7 inch)",
                              @"iPad6,7" : @"iPad Pro (12.9 inch)",
                              @"iPad6,8" : @"iPad Pro (12.9 inch)",
                              @"iPad6,11" : @"iPad 5",
                              @"iPad6,12" : @"iPad 5",
                              @"iPad7,1" : @"iPad Pro2 (12.9 inch)",
                              @"iPad7,2" : @"iPad Pro2 (12.9 inch)",
                              @"iPad7,3" : @"iPad Pro (10.5 inch)",
                              @"iPad7,4" : @"iPad Pro (10.5 inch)",
                              @"iPad7,5" : @"iPad 6",
                              @"iPad7,6" : @"iPad 6",
                              @"iPad7,11": @"iPad 7",
                              @"iPad7,12": @"iPad 7",
                              @"iPad8,1" : @"iPad Pro (11 inch)",
                              @"iPad8,2" : @"iPad Pro (11 inch)",
                              @"iPad8,3" : @"iPad Pro (11 inch)",
                              @"iPad8,4" : @"iPad Pro (11 inch)",
                              @"iPad8,5" : @"iPad Pro3 (12.9 inch)",
                              @"iPad8,6" : @"iPad Pro3 (12.9 inch)",
                              @"iPad8,7" : @"iPad Pro3 (12.9 inch)",
                              @"iPad8,8" : @"iPad Pro3 (12.9 inch)",
                              @"iPad8,9" : @"iPad Pro (11-inch) (2nd generation)",
                              @"iPad8,10": @"iPad Pro (11-inch) (2nd generation)",
                              @"iPad8,11": @"iPad Pro (12.9-inch) (4th generation)",
                              @"iPad8,12" : @"iPad Pro (12.9-inch) (4th generation)",
                        
                              @"iPad11,1" : @"iPad mini 5",
                              @"iPad11,2" : @"iPad mini 5",
                              @"iPad11,3" : @"iPad Air 3",
                              @"iPad11,4" : @"iPad Air 3",
                              @"iPad11,6" : @"iPad 8",
                              @"iPad11,7" : @"iPad 8",
                              @"iPad13,1" : @"iPad Air 4",
                              @"iPad13,2" : @"iPad Air 4",
                              
                              @"AppleTV2,1" : @"Apple TV 2",
                              @"AppleTV3,1" : @"Apple TV 3",
                              @"AppleTV3,2" : @"Apple TV 3",
                              @"AppleTV5,3" : @"Apple TV 4",
                              
                              @"i386" : @"Simulator x86",
                              @"x86_64" : @"Simulator x64",
                              };
        name = dic[model];
        if (!name) name = model;
    });
    return name;
}

+ (NSString *)getMachineName {
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *machineName = [NSString stringWithCString:systemInfo.machine
                                    encoding:NSUTF8StringEncoding];
    return machineName;
}



//MARK: - Other

+ (void)getPhotoExifInfoFromPHAsset {
//    TZImagePickerController *tzImagePickerVc1 = (TZImagePickerController *)self.navigationController;
//    TZAssetModel *model1;
//    if (tzImagePickerVc1.sortAscendingByModificationDate || !_showTakePhotoBtn) {
//        model1 = _models[indexPath.item];
//    } else {
//        model1 = _models[indexPath.item - 1];
//    }
//    PHAsset *asset = model1.asset;
//    HPLog(@"PHAssetMediaSubtypePhotoScreenshot = %ld",PHAssetMediaSubtypePhotoScreenshot);
//    HPLog(@"PHAsset mediaType = %ld, mediaSubtypes = %ld, sourceType = %ld, latitude = %f, longitude = %f, = creationDate = %@, modificationDate = %@, duration = %f, favorite = %d",(long)asset.mediaType,(long)asset.mediaSubtypes,(long)asset.sourceType,asset.location.coordinate.latitude,asset.location.coordinate.longitude,asset.creationDate,asset.modificationDate,asset.duration,asset.favorite);
//    [[PHImageManager defaultManager] requestImageDataForAsset:asset
//                                             options:nil
//                                       resultHandler:
//    ^(NSData *imageData, NSString *dataUTI, UIImageOrientation orientation, NSDictionary *info) {
//        CIImage* ciImage = [CIImage imageWithData:imageData];
//        HPLog(@"Metadata : %@", ciImage.properties);
//        HPLog(@"exif dic = %@",ciImage.properties[(__bridge NSString *)kCGImagePropertyExifDictionary]);
//    }];
//    /*
//     let dict = CFDictionaryCreateMutable(defaultAllocator, 0, nil, nil)
//     let key = Unmanaged.passRetained("name" as NSString).autorelease().toOpaque()
//     let value = Unmanaged.passRetained("007" as NSString).autorelease().toOpaque()
//     CFDictionaryAddValue(dict, key, value)
//     if let p = CFDictionaryGetValue(dict, key) {
//         let result = Unmanaged<NSString>.fromOpaque(p).takeUnretainedValue()
//         print(result)
//     }
//     */
//    return;
}

///生成解码后可直接渲染的image，这是一个耗时操作，需要放在子线程中执行
+ (UIImage *)decodingImage:(UIImage *)image {
    // 1. 从 UIImage 对象中获取 CGImageRef 的引用。这两个结构是苹果在不同层级上对图片的表示方式，UIImage 属于 UIKit，是 UI 层级图片的抽象，用于图片的展示；CGImageRef 是 QuartzCore 中的一个结构体指针，用C语言编写，用来创建像素位图，可以通过操作存储的像素位来编辑图片。这两种结构可以方便的互转：
    CGImageRef imageRef = image.CGImage;

    // 2. 调用 UIImage 的 +colorSpaceForImageRef: 方法来获取原始图片的颜色空间参数。
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
            
    size_t width = CGImageGetWidth(imageRef);
    size_t height = CGImageGetHeight(imageRef);

    // 3. 计算图片解码后每行需要的比特数，由两个参数相乘得到：每行的像素数 width，和存储一个像素需要的比特数4(这里的4，其实是由每张图片的像素格式和像素组合来决定的)
    size_t bytesPerRow = 4 * width;

    // 4. 最关键的函数：调用 CGBitmapContextCreate() 方法，生成一个空白的图片绘制上下文，我们传入了上述的一些参数，指定了图片的大小、颜色空间、像素排列等等属性。
    CGContextRef context = CGBitmapContextCreate(NULL,
                                                 width,
                                                 height,
                                                 8,
                                                 bytesPerRow,
                                                 colorSpace,
                                                 kCGBitmapByteOrderDefault|kCGImageAlphaNoneSkipLast);
    if (context == NULL) {
        return image;
    }
            
    // 5. 调用 CGContextDrawImage() 方法，将未解码的 imageRef 指针内容，写入到我们创建的上下文中，这个步骤，完成了隐式的解码工作。
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), imageRef);

    // 6. 从 context 上下文中创建一个新的 imageRef，这是解码后的图片了。
    CGImageRef newImageRef = CGBitmapContextCreateImage(context);

    // 7. 从 imageRef 生成供UI层使用的 UIImage 对象，同时指定图片的 scale 和 orientation 两个参数。
    UIImage *newImage = [UIImage imageWithCGImage:newImageRef
                                            scale:image.scale
                                      orientation:image.imageOrientation];

    CGContextRelease(context);
    CGImageRelease(newImageRef);
    CGColorSpaceRelease(colorSpace);

    return newImage;
}

+ (UIImage *)getPartImageWithOrigin:(UIImage *)originImage rect:(CGRect)rect {
    CGImageRef imageRef = CGImageCreateWithImageInRect(originImage.CGImage, rect);
    UIImage *image = [UIImage imageWithCGImage:imageRef];
    CGImageRelease(imageRef);
    return image;
}

@end

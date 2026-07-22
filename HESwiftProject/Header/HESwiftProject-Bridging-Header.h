//
//  Use this file to import your target's public headers that you would like to expose to Swift.
//


/**
 OC工程中创建Swift文件 或者 Swift工程中创建OC文件时，系统自动询问是否创建桥接文件 youxi-Bridging-Header.h，系统创建桥接文件时会自动配置访问该文件路径，如果移动桥接文件的位置需要修改访问路径
 Build Settings —> Swift Compiler-General -> Objective-C Bridging Header
 
OC中引用swift
工程配置
Build Settings —> Packaging -> Defines Module 设置为Yes

暴露给OC使用的方法和属性，前面要加上@objc

oc的代码中需要调用swift的文件，需要导入隐式头文件：xxx-Swift.h，xxx-Swift.h在项目中是看不到的，但是确实是可以import的
*/


// MARK: 需要在Swift代码中全局使用的OC代码
#import "HESystemUtils.h"
#import "SFHFKeychainUtils.h"
#import "HEPlayerListViewController.h"
#import "HPVideoEditPreviewVC.h"
#import <TFHpple.h>
#import <YYKit.h>
#import "LaggingMonitor.h"
#import "BSBacktraceLogger.h"

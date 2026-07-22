//
//  PerformanceMonitor.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/3/1.
//  Copyright © 2024 hemeng. All rights reserved.
//

import Foundation
import CrashReporter

public class PerformanceMonitor {
    private var observer: CFRunLoopObserver?
    private var activity: CFRunLoopActivity = .entry
    private var semaphore: DispatchSemaphore?
    private var timeoutCount: Int = 0
    
    public static let shared = PerformanceMonitor()
    
    // 就是runloop有一个状态改变 就记录一下
    private func runLoopObserverCallback() -> CFRunLoopObserverCallBack {
        return { observer, activity, info in
            guard let info = info else {
                return
            }
            let monitor = Unmanaged<PerformanceMonitor>.fromOpaque(info).takeUnretainedValue()
            
            // 记录状态值
            monitor.activity = activity
            
            // 发送信号
            if let semaphore = monitor.semaphore {
                let st = semaphore.signal()
                print("dispatch_semaphore_signal: st=\(st), time: \(monitor.getCurTime())")
            }
            
            switch activity {
            case .entry:// 即将进入RunLoop
                print("runLoopObserverCallBack - kCFRunLoopEntry")
            case .beforeTimers:// 即将处理Timer
                print("runLoopObserverCallBack - kCFRunLoopBeforeTimers")
            case .beforeSources:// 即将处理Source
                print("runLoopObserverCallBack - kCFRunLoopBeforeSources")
            case .beforeWaiting://即将进入休眠
                print("runLoopObserverCallBack - kCFRunLoopBeforeWaiting")
            case .afterWaiting:// 刚从休眠中唤醒
                print("runLoopObserverCallBack - kCFRunLoopAfterWaiting")
            case .exit:// 即将退出RunLoop
                print("runLoopObserverCallBack - kCFRunLoopExit")
            case .allActivities:
                print("runLoopObserverCallBack - kCFRunLoopAllActivities")
            default:
                break
            }
        }
    }
    
    public func start() {
        if self.observer != nil {
            return
        }
        
        // 创建信号
        self.semaphore = DispatchSemaphore.init(value: 0)
        
        // 注册RunLoop状态观察
        let info = Unmanaged<PerformanceMonitor>.passUnretained(self).toOpaque()
        var context = CFRunLoopObserverContext(version: 0, info: info, retain: nil, release: nil, copyDescription: nil)
        //创建Run loop observer对象
        //第一个参数用于分配observer对象的内存
        //第二个参数用以设置observer所要关注的事件，详见回调函数myRunLoopObserver中注释
        //第三个参数用于标识该observer是在第一次进入run loop时执行还是每次进入run loop处理时均执行
        //第四个参数用于设置该observer的优先级
        //第五个参数用于设置该observer的回调函数
        //第六个参数用于设置该observer的运行环境
        self.observer = CFRunLoopObserverCreate(kCFAllocatorDefault, CFRunLoopActivity.allActivities.rawValue, true, 0, runLoopObserverCallback(), &context)
        CFRunLoopAddObserver(CFRunLoopGetMain(), self.observer, .commonModes)
        
        // 在子线程监控时长
        DispatchQueue.global().async {
            while true {
                // 有信号的话 就查询当前runloop的状态
                // 假定连续5次超时50ms认为卡顿(当然也包含了单次超时250ms)
                // 因为下面 runloop 状态改变回调方法runLoopObserverCallBack中会将信号量递增 1,所以每次 runloop 状态改变后,下面的语句都会执行一次
                // dispatch_semaphore_wait:Returns zero on success, or non-zero if the timeout occurred.
                let st = self.semaphore?.wait(timeout: .now() + .milliseconds(50))
                
                if st != .success {// 信号量超时了 - 即 runloop 的状态长时间没有发生变更,长期处于某一个状态下
                    if self.observer == nil {
                        self.timeoutCount = 0
                        self.semaphore = nil
                        self.activity = .entry
                        return
                    }
                    //NSLog(@"st = %ld,activity = %lu,timeoutCount = %d,time:%@",st,self->activity,self->timeoutCount,[self getCurTime]);
                    // kCFRunLoopBeforeSources - 即将处理source kCFRunLoopAfterWaiting - 刚从休眠中唤醒
                    // 获取kCFRunLoopBeforeSources到kCFRunLoopBeforeWaiting再到kCFRunLoopAfterWaiting的状态就可以知道是否有卡顿的情况。
                    // kCFRunLoopBeforeSources:停留在这个状态,表示在做很多事情
                    if self.activity == .beforeSources || self.activity == .afterWaiting {
                        // 发生卡顿,记录卡顿次数
                        self.timeoutCount += 1
                        
                        if self.timeoutCount < 5 {
                            continue // 不足 5 次,直接 continue 当次循环,不将timeoutCount置为0
                        }
                        
                        // 收集Crash信息也可用于实时获取各线程的调用堆栈
                        if let config = PLCrashReporterConfig.init(signalHandlerType: .BSD, symbolicationStrategy: .all),
                           let crashReporter = PLCrashReporter.init(configuration: config),
                           let data = crashReporter.generateLiveReport() {
                            do {
                                let reporter = try PLCrashReport.init(data: data)
                                let report = PLCrashReportTextFormatter.stringValue(for: reporter, with: PLCrashReportTextFormatiOS) ?? "nothing"
                                HELog("---------卡顿信息\n\(report)\n--------------")
                            } catch let error {
                                HELog("---------卡顿信息\n获取失败\(error)\n--------------")
                            }
                        }
                        
//                        let symbals = BSBacktraceLogger.bs_backtraceOfMainThread()
//                        DispatchQueue.global().async {
//                            let symbals = Backtrace.backtraceAllThread()
//                            print("------卡顿信息------")
//                            print(symbals)
//                            print("-------------------")
//                        }
                    }
                }
                //NSLog(@"dispatch_semaphore_wait timeoutCount = 0，time:%@",[self getCurTime]);
                self.timeoutCount = 0
            }
        }
    }
    
    private func getCurTime() -> String {
        return ""
    }
}




class MainThreadMonitor {
    static let shared = MainThreadMonitor()
    
    private var semaphore: DispatchSemaphore?
    private var isMonitoring: Bool = false
    private var interval: TimeInterval = 0.2
    private var timeout: Bool = false
    
    private init() {}
    
    func start() {
        if isMonitoring { return }
        isMonitoring = true
        semaphore = DispatchSemaphore(value: 0)
        
        DispatchQueue.global(qos: .default).async { [weak self] in
            guard let self = self else { return }
            
            while self.isMonitoring {
                self.timeout = true
                
                DispatchQueue.main.async {
                    self.timeout = false
                    self.semaphore?.signal()
                }
                
                Thread.sleep(forTimeInterval: self.interval)
                
                if self.timeout {
                    if let config = PLCrashReporterConfig.init(signalHandlerType: .BSD, symbolicationStrategy: .all),
                       let crashReporter = PLCrashReporter.init(configuration: config),
                       let data = crashReporter.generateLiveReport() {
                        do {
                            let reporter = try PLCrashReport.init(data: data)
                            let report = PLCrashReportTextFormatter.stringValue(for: reporter, with: PLCrashReportTextFormatiOS) ?? "nothing"
                            HELog("---------卡顿信息\n\(report)\n--------------")
                        } catch let error {
                            HELog("---------卡顿信息\n获取失败\(error)\n--------------")
                        }
                    }
                }
                
                self.semaphore?.wait()
            }
        }
    }
    
    func stop() {
        isMonitoring = false
    }
}

//
//  GCDViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

// https://www.jianshu.com/p/fb143554a266

class GCDViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        //testCancelWorkItem()
        testWorkItemWait()
        //testInitiallyInactive()
        //testQueueTarget()
        //testThrottle()
    }
    
    // 如果任务放入队列中，在任务执行之前调用了cancel()， 那么这个任务将不会被Queue执行
    // 如果任务已经在执行中了， 调用了cancel()， 那么将直接终止任务的执行
    private final func testCancelWorkItem() {
        let workItem = DispatchWorkItem {
            HELog("call workItem")
        }
        DispatchQueue.main.asyncAfter(deadline: .now()+1) {
            HELog("workItem \(workItem.isCancelled)")
        }
        DispatchQueue.main.asyncAfter(deadline: .now()+3, execute: workItem)
        workItem.cancel()
    }
    
    private final func testWorkItemWait() {
        let queue = DispatchQueue(label: "queue", attributes: .concurrent)
        let workItem1 = DispatchWorkItem {
            sleep(3)
            HELog("workItem1")
        }
                
        let workItem2 = DispatchWorkItem {
            sleep(1)
            HELog("workItem2")
        }
                    
        queue.async(execute: workItem1)
        HELog("before waiting")
        workItem1.wait() // 等待item1任务执行完, 执行后面任务
        queue.async(execute: workItem2)
        workItem2.wait()
        HELog("after waiting")
        /*
         "15:18:12:7430 GCDViewController.swift:[34] before waiting"
         "15:18:15:7480 GCDViewController.swift:[25] workItem1"
         "15:18:16:7540 GCDViewController.swift:[30] workItem2"
         "15:18:16:7560 GCDViewController.swift:[38] after waiting"
         */
    }

    private final func testInitiallyInactive() {
        /// `DispatchQueue.Attributes.initiallyInactive` 标识加入队列的任务不会立即执行，直到手动调用 `activate`
        let queue = DispatchQueue(label: "com.he.swift.queue", attributes: [.initiallyInactive, .concurrent])
        HELog("queue")
        queue.async {
            HELog("call queue")
        }
        DispatchQueue.main.asyncAfter(deadline: .now()+5) {
            queue.activate()
        }
    }
    
    private final func testQueueTarget() {
        // target: 将所有块从当前调度队列重定向到指定的目标队列。使用目标队列将工作从几个不同的队列重定向到单个队列。这样做以最大程度地减少应用程序使用的线程总数，同时仍保留所需的执行语义。如果一个dispatch queue有目标队列，系统是不会给这个队列分配线程的，除非他的目标队列是全局队列
        
        
        // 如果队列设置了target，他是否分配线性是根据它的目标队列，在串行队列执行异步操作只会创建一个线程，所以当设置了target,打印的所有线程都是一样的。如果不设置target，并发队列执行异步操作是会创建多个线程，所以打印的线程都是不一样的。
//        let queue1 = DispatchQueue.init(label: "串行队列1")
//        let queue2 = DispatchQueue.init(label: "并发队列",attributes: .concurrent,target: queue1)
//        for i in 0..<10 {
//            queue2.async {
//                HELog("queue2 任务\(i)",Thread.current)
//            }
//        }
        
        
        // 下面代码queue2和queue3是串行队列，target是并发队列。将queue2和queue3的target设置成queue1，保证了queue2和queue3各自内部都是串行执行的，queue2和queue3之间是并发执行的
        let queue1 = DispatchQueue.init(label: "并发队列1", attributes: .concurrent)
        let queue2 = DispatchQueue.init(label: "串行队列2", target: queue1)
        let queue3 = DispatchQueue.init(label: "串行队列3", target: queue1)

        for i in 0..<10 {
            queue2.async {
                HELog("queue2 任务\(i)")
            }

            queue3.async {
                HELog("***queue3 任务\(i)")
            }
        }
    }
    
    
    private let throttle = Throttle()
    private func testThrottle() {
        for _ in 0..<10 {
            sleep(1)
            throttle.call {
                let date = Date()
                HELog("XQ:\(date.timeIntervalSince1970)")
            }
        }
    }
    
    private let debouncer = Debouncer()
    private func testDebouncer() {
        for i in 0..<100 {
            let delay = i % 2 == 0 ? 1 : 3
            sleep(UInt32(delay))
            debouncer.call {
                let date = Date()
                HELog("XQ:\(date.timeIntervalSince1970)")
            }
        }
    }
}



// 数据节流器
class Throttle {
    private let label: String
    private let interval: Int
    private let queue: DispatchQueue
    private var workItem: DispatchWorkItem?
    private var lock: DispatchSemaphoreWrapper
    private var lastTime: Date = Date()
    
    /// interval: 单位毫秒
    init(label: String = "Throttler", interval: Int = 500) {
        self.label = label
        self.interval = interval
        self.queue = DispatchQueue(label: label)
        self.lock = DispatchSemaphoreWrapper(value: 1)
    }
    
    func call(_ callback: @escaping (() -> ())) {
        self.lock.sync {
            self.workItem?.cancel()
            self.workItem = DispatchWorkItem { [weak self] in
                self?.lastTime = Date()
                callback()
            }
            if let workItem = self.workItem {
                let new = Date()
                let delay = new.timeIntervalSince1970 - lastTime.timeIntervalSince1970 > Double(self.interval)/1000 ? DispatchTimeInterval.milliseconds(0) : DispatchTimeInterval.milliseconds(self.interval)
                self.queue.asyncAfter(deadline: .now() + delay, execute: workItem)
                
            }
        }
    }
}

// 网络防抖
class Debouncer {
    private let label: String
    private let interval: Int
    private let queue: DispatchQueue
    private var workItem: DispatchWorkItem?
    private var lock: DispatchSemaphoreWrapper
    
    /// interval: 单位毫秒
    init(label: String = "Debouncer", interval: Int = 500) {
        self.label = label
        self.interval = interval
        self.queue = DispatchQueue(label: label)
        self.lock = DispatchSemaphoreWrapper(value: 1)
    }
    
    func call(_ callback: @escaping (() -> ())) {
        self.lock.sync {
            self.workItem?.cancel()
            self.workItem = DispatchWorkItem {
                callback()
            }
            
            if let workItem = self.workItem {
                self.queue.asyncAfter(deadline: .now() + DispatchTimeInterval.milliseconds(interval), execute: workItem)
            }
        }
    }
}

struct DispatchSemaphoreWrapper {
    private var lock: DispatchSemaphore
    
    init(value: Int) {
        self.lock = DispatchSemaphore(value: value)
    }
    
    func sync(excute: () -> ()) {
        _ = lock.wait(timeout: DispatchTime.distantFuture)
        lock.signal()
        excute()
    }
}


//
//  HEMetricManagerSubscriber.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/3/11.
//  Copyright © 2024 hemeng. All rights reserved.
//

// 引入
import MetricKit

class AppMetrics: NSObject, MXMetricManagerSubscriber {
    override init() {
        super.init()
        // 初始化时让 MXMetricManager 引用当前类的实例
        MXMetricManager.shared.add(self)
    }

    deinit {
        // 析构时让 MXMetricManager 移除对自身的引用
        MXMetricManager.shared.remove(self)
    }
    
    // 实现 delegate回调
    // 可以聚合相同类型的数据，比如能耗的打点和 CPU 的使用数据
    // 性能信息
    func didReceive(_ payloads: [MXMetricPayload]) {
        for item in payloads {
            print("MXMetricPayload = \(item)")
            print("json = \(item.jsonRepresentation())")
            print("dictionary = \(item.dictionaryRepresentation())")
        }
    }
    // 诊断信息
    @available(iOS 14.0, *)
    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for item in payloads {
            print("MXDiagnosticPayload = \(item)")
            print("json = \(item.jsonRepresentation())")
            print("dictionary = \(item.dictionaryRepresentation())")
        }
    }
}

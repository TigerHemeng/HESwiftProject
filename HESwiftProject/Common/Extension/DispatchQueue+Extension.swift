//
//  DispatchQueueExtension.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/23.
//  Copyright © 2020 hemeng. All rights reserved.
//

extension DispatchQueue {
    // *** 类方法用命名空间有点问题 ***
    private static var _onceTracker = [String]()
    public static func once(token: String, block: () -> ()) {
        objc_sync_enter(self)
        defer {
            objc_sync_exit(self)
        }
        if _onceTracker.contains(token) {
            return
        }
        _onceTracker.append(token)
        block()
    }
}

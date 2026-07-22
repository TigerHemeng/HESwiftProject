//
//  PropertyWrapper.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/5.
//  Copyright © 2024 hemeng. All rights reserved.
//

import Foundation

/**
 属性包装器总结篇：https://juejin.cn/post/6844904018121064456#heading-2
 
 Implementing Atomic Property Wrapper:
 https://www.vadimbulavin.com/swift-atomic-properties-with-property-wrappers/
 */

struct TestStruct {
    @LockAtomic var x: Int = 0
    @Atomic var arr: [Int] = []
    
    func foo() {
        //debugPrint(x) // `wrappedValue`
        //debugPrint(_x) // wrapper type itself
        //debugPrint($x) // `projectedValue`
        
        // 我们可以通过在变量名称上添加下划线来访问包装器类型
        _x.foo() // $x.foo()
        
        /**
         Although get and set are individually atomic, the combination of both is not. Incrementing x is not atomic, since it first calls `get` and then `set`:
         
         var value = TestStruct()
         value.x += 1 // ❌ Not atomic
         */
        $x.mutate { $0 += 1 } // ✅ Atomic operation
        
        /**
         When we update a value in a collection (Array, Set and Dictionary), both `get` and `set` are called. Make sure to use the mutate() method in such cases:
         
         var value = TestStruct()
         value.arr[1] = 123 // ❌ This is not atomic
         value.arr.append(2) // ❌ This is not atomic
         */
        $arr.mutate {
            $0[0] = 1
            //$0.append(2)
            //$0.remove(at: 1)
        } // ✅ Atomic operation
    }
}

@propertyWrapper
public struct UserDefault<Value> {
    let key: String
    var defaultValue: Value
    
    public var wrappedValue: Value {
        get {
            UserDefaults.standard.object(forKey: key) as? Value ?? defaultValue
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
}

@propertyWrapper
public class LockAtomic<T> {
    private var value: T
    private let lock = NSLock()

    public init(wrappedValue value: T) {
        self.value = value
    }

    public var wrappedValue: T {
        get { getValue() }
        set { setValue(newValue: newValue) }
    }
    
    // 合成包装器默认具有private访问级别。 我们可以使用projection来解决这一问题。通过定义projectedValue属性，属性包装器可以公开更多API。 对projectedValue的类型没有任何限制
    public var projectedValue: LockAtomic<T> { return self }

    // 加锁处理获取数据
    private func getValue() -> T {
        lock.lock()
        defer { lock.unlock() }

        return value
    }

    // 设置数据加锁
    private func setValue(newValue: T) {
        lock.lock()
        defer { lock.unlock() }

        value = newValue
    }
    
    public func mutate(_ mutation: (inout T) -> Void) {
        lock.lock()
        defer { lock.unlock() }
        
        mutation(&value)
    }
    
    // 在属性包装器中提供额外的行为通常很有用，我们可以通过在变量名称上添加下划线来访问包装器类型
    public func foo() {
        debugPrint("call foo")
    }
}


@propertyWrapper
public class Atomic<Value> {
    private let queue = DispatchQueue(label: "com.hemeng.atomic")
    private var value: Value

    public init(wrappedValue: Value) {
        self.value = wrappedValue
    }
    
    public var projectedValue: Atomic<Value> { return self }
    
    public var wrappedValue: Value {
        get {
            return queue.sync { value }
        }
        set {
            queue.sync { value = newValue }
        }
    }
    
    public func mutate(_ mutation: (inout Value) -> Void) {
        return queue.sync {
            mutation(&value)
        }
    }
}

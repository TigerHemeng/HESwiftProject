//
//  HENameSpace.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/23.
//  Copyright © 2020 hemeng. All rights reserved.
//

//定义一个泛型类HEWrapper，使用泛型Base
public struct HEWrapper<Base> {
    public let base: Base
    public init(_ base: Base) {
        self.base = base
    }
}

//定义支持泛型的协议 HECompatible，并通过协议扩展提供协议的默认实现，返回实现泛型类 HEWrapper 的对象自身
public protocol HECompatible { }

extension HECompatible {
    /// Gets a namespace holder for HEWrapper compatible types.
    public var he: HEWrapper<Self> {
        get { return HEWrapper(self) }
        set { }
    }
    
    public static var he: HEWrapper<Self>.Type { HEWrapper<Self>.self }
}

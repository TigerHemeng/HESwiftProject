//
//  HEExtension.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/23.
//  Copyright © 2020 hemeng. All rights reserved.
//

import CommonCrypto
//遵守了HEWrappable协议的类才能使用 .he
extension String: HECompatible { }

// String 命名空间 he 中的函数
extension HEWrapper where Base == String {
    ///md5加密
    public func md5() -> String {
        let str = base.cString(using: .utf8)
        let strLen = CC_LONG(base.lengthOfBytes(using: .utf8))
        let digestLen = Int(CC_MD5_DIGEST_LENGTH)
        let result = UnsafeMutablePointer<CUnsignedChar>.allocate(capacity: digestLen)
        CC_MD5(str!, strLen, result)
        let md5String = NSMutableString()
        for i in 0..<digestLen {
            md5String.appendFormat("%02x", result[i])
        }
        result.deallocate()
        return String(format: md5String as String)
    }
    
    ///字符串内容全部为空格或者换行
    public var isBlank: Bool {
        return base.allSatisfy {$0.isWhitespace || $0.isNewline}
    }
    
    ///如果包含中文或空格，则返回转码后的字符串
    public var encodingUrl: String {
        if isContainsChineseWord || isContainsWhitespace {
            return base.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        } else {
            return base
        }
    }
    
    ///字符串是否包含空格
    public var isContainsWhitespace: Bool {
        return !(base.allSatisfy {!($0.isWhitespace)})
    }
    
    ///判断字符串是否含有中文
    public var isContainsChineseWord: Bool {
        return !(base.allSatisfy {$0 < "\u{4E00}" || $0 > "\u{9FA5}"})
    }
    
    /// 截取到任意位置,不包含这个位置
    public func subString(to: Int) -> String {
        let index: String.Index = base.index(base.startIndex, offsetBy: to)
        return String(base[..<index])
    }
    
    /// 从任意位置开始截取
    public func subString(from: Int) -> String {
        let index: String.Index = base.index(base.startIndex, offsetBy: from)
        return String(base[index ..< base.endIndex])
    }
    
    /// 从任意位置开始截取到任意位置
    public func subString(from: Int, to: Int) -> String {
        let beginIndex = base.index(base.startIndex, offsetBy: from)
        let endIndex = base.index(base.startIndex, offsetBy: to)
        return String(base[beginIndex...endIndex])
    }
}


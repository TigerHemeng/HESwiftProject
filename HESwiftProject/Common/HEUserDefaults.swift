//
//  HEUserDefaults.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/1.
//  Copyright © 2023 hemeng. All rights reserved.
//

import Foundation

/*
参考：
 https://medium.com/axel-springer-tech/swift-property-wrappers-user-defaults-and-unique-default-values-e8725d7154a2

 https://www.jianshu.com/p/3796886b4953
*/

extension UserDefaults {
    /*
     定义不同的结构给key分组更好地关联上下文，可读性更好
     use example: UserDefaults.UserInfo.name = "Mike"
     */
    
    public struct UserInfo {
        @UserDefault(key: "userName", defaultValue: "")
        public static var name: String
    }
    
    public struct AppConfig {
        @UserDefault(key: "isShowAlert", defaultValue: false)
        public static var isShowAlert: Bool
    }
}

//
//  AppDelegate.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/6/22.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let metrics = AppMetrics()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        //(CFAbsoluteTimeGetCurrent() - launchStartTime) * 1000.0) ms
        if #available(iOS 11.0, *) {
            // 设置UIScrollView不需要适配安全距离
            UIScrollView.appearance().contentInsetAdjustmentBehavior = UIScrollView.ContentInsetAdjustmentBehavior.never
        }
        UITableView.appearance().estimatedRowHeight = 0
        UITableView.appearance().estimatedSectionHeaderHeight = 0
        UITableView.appearance().estimatedSectionFooterHeight = 0
        
        window = UIWindow.init(frame: UIScreen.main.bounds)
        window!.backgroundColor = .white
        window!.rootViewController = HETabBarController()
        window!.makeKeyAndVisible()
        
        //PerformanceMonitor.shared.start()
        //MainThreadMonitor.shared.start()
        
        return true
    }
    
    /*
     示例：
     输入："()"      输出：true
     输入："()[]{}"  输出：true
     输入："(]"      输出：false
     输入："([)]"    输出：false
     */
    // 时间复杂度 O(n)，空间复杂度 O(n)
    func isMatch(str: String) -> Bool {
        let dic = [")": "(",
                   "]": "[",
                   "}": "{"]
        var charArray = [String]()
        for index in 0..<str.count {
            let char = str.he.subString(from: index, to: index+1)
            if let preChar = charArray.last, dic[char] == preChar {
                charArray = charArray.dropLast()
            } else {
                charArray.append(char)
            }
        }
        
        return charArray.isEmpty
    }
    
    
    

    // MARK: UISceneSession Lifecycle

//    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
//        // Called when a new scene session is being created.
//        // Use this method to select a configuration to create the new scene with.
//        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
//    }
//
//    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
//        // Called when the user discards a scene session.
//        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
//        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
//    }
}



class NodeList {
    var list: [Node] = []
    var first: Node!
}

class Node {
    var value: Int = 0
    //var previous: Node?
    var next: Node?
}

func check(data: NodeList) -> Bool {
    guard var node = data.first else { return false}
    
    var previousValues = Set<Int>()
    var isCycle = false
    while let next = node.next {
        if previousValues.contains(next.value) {
            isCycle = true
            break
        }
        
        previousValues.insert(node.value)
        node = next
    }
    
    return isCycle
}

func findMaxCycleString() {
    let str = "ABCBD"
    var dic:[String: [Int]] = [:]
    for i in 0..<str.count {
        let c = str.he.subString(from: 0, to: i+1)
        var locations = dic[c] ?? []
        locations.append(i)
        dic[c] = locations
    }
    var max: (Int, Int) = (0,0)
    var maxLength = 0
    for (c, locations) in dic {
        if locations.count > 2 {
            let len = locations.last! - locations.first!
            if len > maxLength {
                maxLength = len
                max = (locations.first!, locations.last!)
            }
        }
    }
    let subStr = str.he.subString(from: max.0, to: max.1)
}

//
//  HECommonDefine.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit


public let HE_USER_DEFAULT = UserDefaults.standard

/// keyWindow
public let KEY_WINDOW: UIWindow = {
    return UIApplication.shared.keyWindow ?? UIWindow()
}()


// MARK: - 全局变量
public let kScreenWidth = UIScreen.main.bounds.width
public let kScreenHeight = UIScreen.main.bounds.height

// 20/47
public let kTopSafeHeight: CGFloat = KEY_WINDOW.safeAreaInsets.top
// 0/34
public let kBottomSafeHeight: CGFloat = KEY_WINDOW.safeAreaInsets.bottom
public let kStatusBarHeight: CGFloat = kTopSafeHeight
public let kNavBarRealHeight: CGFloat = 44.0
public let kNavBarHeight: CGFloat = kNavBarRealHeight + kStatusBarHeight
public let kTabBarRealHeight: CGFloat = 49.0
public let kTabBarHeight: CGFloat = kTabBarRealHeight + kBottomSafeHeight

///是否为刘海屏
public let kIsBangsScreen: Bool = {
    if #available(iOS 11.0, *) {
        if KEY_WINDOW.safeAreaInsets.top > 0 {
            return true
        }
    }
    return false
}()


// MARK: - UIFont
public func FontRegular(size: CGFloat) -> UIFont {
    return UIFont(name: "Roboto-Regular", size: size) ?? UIFont.systemFont(ofSize: size, weight: .regular)
}

public func FontMedium(size: CGFloat) -> UIFont {
    return UIFont(name: "Roboto-Medium", size: size) ?? UIFont.systemFont(ofSize: size, weight: .bold)
}

public func FontBold(size: CGFloat) -> UIFont {
    return UIFont(name: "Roboto-Bold", size: size) ?? UIFont.systemFont(ofSize: size, weight: .bold)
}


// MARK: - UIColor
/// e.g. 0xFFFFFF
public func HEColor(rgbValue: UInt, alpha: Double = 1.0) -> UIColor {
    return UIColor.he.colorRGB(rgbValue, alpha: alpha)
}

public func HEColor(hexStr: String, alpha: CGFloat? = nil) -> UIColor {
    return UIColor.he.colorWithHexString(hexStr, alpha: alpha) ?? UIColor.white
}


// MARK: - 获取图片
public func HEImage(named: String) -> UIImage? {
    return UIImage(named: named)
}


// MARK: - Log
public func HELog<T>(_ msg : T, file : String = #file, lineNum : Int = #line) {
    #if DEBUG
        let fileName = (file as NSString).lastPathComponent
        print("\(getDateFormatterOfLog.string(from: Date())) \(fileName):[\(lineNum)] \(msg)")
    #endif
}

/// HELog 打印的日期格式
private let getDateFormatterOfLog: DateFormatter = {
    let formatter = DateFormatter.init()
    formatter.dateStyle = DateFormatter.Style.medium
    formatter.timeStyle = DateFormatter.Style.short
    formatter.dateFormat = "HH:mm:ss:SSSS"
    return formatter
}()

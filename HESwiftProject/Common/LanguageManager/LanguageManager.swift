//
//  LanguageManager.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/7.
//  Copyright © 2023 hemeng. All rights reserved.
//

import Foundation

// **请先详细阅读本目录的README.md文件**

public func localizedStr(_ key: String) -> String {
    return HELanguageManager.localizedString(forKey: key)
}

@objcMembers
public class HELanguageManager: NSObject {
    public enum Language: String {
        /// 英语
        case English = "en"
        
        /// 阿拉伯语
        case Arabic = "ar"
    }

    public static let languageConfigs = [(title: "English", language: Language.English), (title: "عربي", language: Language.Arabic)]
    
    private var languageBundle: Bundle?
    private var appLanguage: Language?
    
    public static let shared: HELanguageManager = {
        let instance = HELanguageManager.init()
        return instance
    }()
    
    public static func localizedString(forKey key: String) -> String {
        return HELanguageManager.shared.localizedString(forKey: key)
    }
    
    // table的值对应系统创建多语言文件Localizable.strings的文件名，如果是使用自定义的文件名则table需要对应修改
    public func localizedString(forKey key: String, value: String = "", table: String = "Localizable") -> String {
        if let bundle = self.languageBundle {
            return bundle.localizedString(forKey: key, value: value, table: table)
        } else if let appLanguage = getAppLanguageInDisk() {
            // 已设置过App语言
            setNewLanguageBundle(languageStr: appLanguage)
            if let bundle = self.languageBundle {
                return bundle.localizedString(forKey: key, value: value, table: table)
            }
        } else {
            // 根据系统语言设置App语言
            let languages = UserDefaults.standard.object(forKey: "AppleLanguages") as! [String]
            let preferredLanguage = languages[0]
            //debugPrint("preferredLanguage = \(preferredLanguage)")
            setNewLanguageBundle(languageStr: preferredLanguage)
            if let bundle = self.languageBundle {
                return bundle.localizedString(forKey: key, value: value, table: table)
            }
        }
        
        return ""
    }
    
    @discardableResult
    public func setNewLanguageBundle(languageStr: String) -> Bool {
        let mainBundle = Bundle.main
        if languageStr.hasPrefix(Language.Arabic.rawValue) {
            guard let path = mainBundle.path(forResource: "ar", ofType: "lproj") else { return false }
            self.languageBundle = Bundle(path: path)
            setAppLanguageInDisk(Language.Arabic.rawValue)
            appLanguage = .Arabic
        } else {
            guard let path = mainBundle.path(forResource: "en", ofType: "lproj") else { return false }
            self.languageBundle = Bundle(path: path)
            setAppLanguageInDisk(Language.English.rawValue)
            appLanguage = .English
        }
        return true
    }
    
    /// 是否使用从右到左的布局模式
    public func isRTLLayout() -> Bool {
        let language = getCurrentAppLanguage()
        if language == .Arabic {
            return true
        } else {
            return false
        }
    }
    
    public func getCurrentAppLanguage() -> Language {
        if let language = appLanguage {
            return language
        }
        
        // 调用一下localizedString确保已设置过AppLanguage
        let _ = localizedString(forKey: "")
        
        return Language(rawValue: getAppLanguageInDisk() ?? "") ?? .English
    }
    
    // MARK: Disk read/write
    private func setAppLanguageInDisk(_ language: String) {
        UserDefaults.standard.set(language, forKey: "HEAppLanguage")
        UserDefaults.standard.synchronize()
    }
    
    private func getAppLanguageInDisk() -> String? {
        return UserDefaults.standard.string(forKey: "HEAppLanguage")
    }
}

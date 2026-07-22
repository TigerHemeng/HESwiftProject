//
//  StorageViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/2/1.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

enum TopicType: Int, Codable {
    ///图文
    case imageText = 1
    ///电影
    case movie = 3
    ///番剧
    case teleplay = 4
    ///综艺
    case variety = 5
    ///书籍
    case book = 6
    ///音乐链接
    case musicLink = 7
    ///视频
    case video = 8
}

struct YXTopicModel: Codable {
    ///话题标题
    var content: String
    ///话题ID
    var topicId: Int
    ///话题类型:1-图文;2-视频;3-电影;4-番剧;5-综艺;6-书籍
    var type: TopicType
}

class StorageViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    // MARK: - 存储自定义Model JSONEncoder/JSONDecoder
    // Model字段支持枚举类型，通过JSONEncoder把model处理成二进制数据存入UserDefaults，这种方式不需要Model实现 `init(coder aDecoder: NSCoder)`和`encode(with aCoder: NSCoder)`
    private func storageRecordTopicModels() {
        let recordTopicModels = [YXTopicModel]()
        
        var encodeDatas = [Data]()
        let encoder = JSONEncoder()
        for model in recordTopicModels {
            if let data = try? encoder.encode(model) {
                encodeDatas.append(data)
            }
        }
        UserDefaults.standard.setValue(encodeDatas, forKey: "YXRecordTopicKey")
        UserDefaults.standard.synchronize()
    }
    
    private func getRecordTopicModels() -> [YXTopicModel]? {
        let object = UserDefaults.standard.object(forKey: "YXRecordTopicKey")
        guard let datas = object as? [Data] else {
            return nil
        }
        var models = [YXTopicModel]()
        let decoder = JSONDecoder()
        for data in datas {
            if let object = try? decoder.decode(YXTopicModel.self, from: data) {
                models.append(object)
            }
        }
        return models
    }
    
    // MARK: - 存储自定义Model 归档
    // 归档的适用参考：https://www.jianshu.com/p/185e9ea021a2
    private let YXCurrentSelectTheme = "YXCurrentSelectTheme"
    private(set) lazy var selectedTheme: YXThemeModel? = {
        if let localData = UserDefaults.standard.value(forKey: YXCurrentSelectTheme) as? Data,
           let localModel = NSKeyedUnarchiver.unarchiveObject(with: localData) as? YXThemeModel {//之前已经选择过的主题
            return localModel
        }
        return nil
    }()
    
    func updateSelectTheme(with themeModel: YXThemeModel) {
        //所选的主题更新到本地
        let archivedData = NSKeyedArchiver.archivedData(withRootObject: themeModel)
        UserDefaults.standard.set(archivedData, forKey: YXCurrentSelectTheme)
        UserDefaults.standard.synchronize()
        
        self.selectedTheme = themeModel
    }
}




class YXThemeModel: NSObject, NSCoding, Codable {
    var id: Int
    var name: String
    var url: String //主题的背景图
    
    init(id: Int, name: String, url: String) {
        self.id = id
        self.name = name
        self.url = url
    }
    
    required convenience init(coder aDecoder: NSCoder) {
        let id = aDecoder.decodeInteger(forKey: "id")
        let name = aDecoder.decodeObject(forKey: "name") as! String
        let url = aDecoder.decodeObject(forKey: "url") as! String
        self.init(id: id, name: name,url: url)
    }

    func encode(with aCoder: NSCoder) {
        aCoder.encode(id, forKey: "id")
        aCoder.encode(name, forKey: "name")
        aCoder.encode(url, forKey: "url")
    }
}

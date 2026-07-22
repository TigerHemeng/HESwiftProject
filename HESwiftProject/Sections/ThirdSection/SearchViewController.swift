//
//  SearchViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/2/1.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

// 设置UISearchBar，https://www.jianshu.com/p/7e49a1c656e7 或者参考有戏YXTopicSearchView
class HESearchBar: UISearchBar {
    init() {
        super.init(frame: .zero)
        
        // .default/.prominent显示搜索框背景，.minimal不显示背景
        self.searchBarStyle = .minimal
        
        // tintColor 光标颜色
        self.tintColor = .orange
        
        // barTintColor 搜索框背景颜色
        //self.barTintColor = .white
        
        // 背景图
        //self.backgroundImage =
        
        // 设置搜索框背景图，可以去除搜索框上下两条线
        self.setBackgroundImage(UIImage(), for: .any, barMetrics: .default)
        
        // 设置搜索框文本框的背景图片
        //self.setSearchFieldBackgroundImage(nil, for: .normal)
        
        // 修改🔍图标
        //self.setImage(UIImage(named: "ic_search"), for: .search, state: .normal)
        
        // 修改清除图标
        //self.setImage(UIImage(named: "ic_textfield_clear"), for: .clear, state: .normal)
        
        // 搜索框中文本框的偏移量
        //self.searchFieldBackgroundPositionAdjustment = UIOffset(horizontal: 5, vertical: 5)
        
        // 搜索框中文本框的文本偏移量
        //self.searchTextPositionAdjustment = UIOffset(horizontal: 5, vertical: 5)
        
        //  设置搜索框图标的偏移量
        self.setPositionAdjustment(UIOffset(horizontal: 0, vertical: 0), for: .search)
        
        // 显示取消按钮 Default is false
        //self.showsCancelButton = true
        
        /*
        //搜索框设置
        if let searchTextField = self.searchTextField as? UISearchTextField {
            searchTextField.font = UIFont.systemFont(ofSize: 14, weight: .medium)
            searchTextField.textColor = kYXColor_Text_Light2
            searchTextField.layer.cornerRadius = 18
            searchTextField.clipsToBounds = true
            if searchTextField.responds(to: #selector(getter: UITextField.attributedPlaceholder)) {
                let attributeDict = [NSAttributedString.Key.foregroundColor:kYXColor_Text_Light4 ,NSAttributedString.Key.font:UIFont.systemFont(ofSize: 14, weight: .medium)] as [NSAttributedString.Key : Any]
                searchTextField.attributedPlaceholder = NSAttributedString(string: yxstr_search_topic, attributes: attributeDict)
            }
        }
         */
        
        //设置取消按钮的样式
        UIBarButtonItem.appearance(whenContainedInInstancesOf: [UISearchBar.self]).title = "Cancel"
        UIBarButtonItem.appearance(whenContainedInInstancesOf: [UISearchBar.self]).tintColor = .cyan
        UIBarButtonItem.appearance(whenContainedInInstancesOf: [UISearchBar.self]).setTitleTextAttributes([NSAttributedString.Key.font:UIFont.systemFont(ofSize: 14)], for: .normal)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /*
     UISearchBarDelegate代理方法
     // 1. 将要开始编辑文本时会调用该方法，返回 NO 将不会变成第一响应者
     - (BOOL)searchBarShouldBeginEditing:(UISearchBar *)searchBar;
     // 2. 开始输入文本会调用该方法
     - (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar;
     // 3. 将要结束编辑文本时会调用该方法，返回 NO 将不会释放第一响应者
     - (BOOL)searchBarShouldEndEditing:(UISearchBar *)searchBar;
      // 4. 结束编辑文本时调用该方法
     - (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar;
     // 5. 文本改变会调用该方法（包含clear文本）
     - (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText;
     // 6. 文字改变前会调用该方法，返回NO则不能加入新的编辑文字
     - (BOOL)searchBar:(UISearchBar *)searchBar shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text ;

     // 7. 键盘上的搜索按钮点击的会调用该方法
     - (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar;
     // 8. 搜索框右侧图书按钮点击会调用该方法
     - (void)searchBarBookmarkButtonClicked:(UISearchBar *)searchBar ;
      // 9.点击取消按钮会调用该方法
     - (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar;
     // 10.搜索结果列表按钮被按下会调用该方法
     - (void)searchBarResultsListButtonClicked:(UISearchBar *)searchBar ;
     // 11. 搜索框的附属按钮视图中切换按钮会调用该方法
     - (void)searchBar:(UISearchBar *)searchBar selectedScopeButtonIndexDidChange:(NSInteger)selectedScope;
     */
}

class SearchViewController: HEViewController {
    private var data: [(code: String, title: String, localizedTitle: String)] = []
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView.init(frame: self.view.bounds, style: .plain)
        tableView.backgroundColor = .white
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: UITableViewCell.reuseId)
        tableView.rowHeight = 45
        tableView.dataSource = self
        tableView.delegate = self
        return tableView
    }()
    
    private lazy var searchController: UISearchController = {
        let searchResult = SearchResultViewController()
        searchResult.searchSource = data
        // 也可以不设置searchResultsController，使用当前界面的tableView展示搜索结果，根据searchController.isActive属性判断当前应展示全部数据还是搜索结果数据
        let searchController = UISearchController.init(searchResultsController: searchResult)
        searchController.searchResultsUpdater = searchResult
        searchController.delegate = self
        // 响应输入框键盘弹出时隐藏NavigationBar，default is true
        searchController.hidesNavigationBarDuringPresentation = true
        // 响应输入框键盘弹出时界面增加一层半透明遮罩层，default is false
        searchController.obscuresBackgroundDuringPresentation = true
        
        // 自定义searchBar UI
        // barTintColor 搜索框背景颜色
        searchController.searchBar.barTintColor = self.view.backgroundColor
        // 设置搜索框背景图，可以去除搜索框上下两条线
        searchController.searchBar.setBackgroundImage(UIImage(), for: .any, barMetrics: .default)
        
        // 特殊需求，一般不用修改这个
        // 🔍图标修改偏移量，显示在搜索框中间位置
        let textFieldMargin = 8.0
        let searchIconWidth = 20.5
        let searchIconLeading = 6.0
        let placeholderWidth = 54.5
        let offsetX = ((kScreenWidth - textFieldMargin*2) - (searchIconWidth + 4 + placeholderWidth)) / 2 - searchIconLeading
        searchController.searchBar.setPositionAdjustment(UIOffset(horizontal: offsetX, vertical: 0), for: .search)
        
        return searchController
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        prepareData()
        
        tableView.tableHeaderView = searchController.searchBar
        self.view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func prepareData() {
        let interfaceLanguageCode = "en"
        let enLocale = Locale(identifier: "en")
        var languages: [(String, String, String)] = []
        var addedLanguages = Set<String>()
        for code in popularTranslationLanguages {
            if let title = enLocale.localizedString(forLanguageCode: code) {
                let languageLocale = Locale(identifier: code)
                let subtitle = languageLocale.localizedString(forLanguageCode: code) ?? title
                let value = (code, title.capitalized, subtitle.capitalized)
                if code == interfaceLanguageCode {
                    languages.insert(value, at: 0)
                } else {
                    languages.append(value)
                }
                addedLanguages.insert(code)
            }
        }

        for code in supportedTranslationLanguages {
            if !addedLanguages.contains(code), let title = enLocale.localizedString(forLanguageCode: code) {
                let languageLocale = Locale(identifier: code)
                let subtitle = languageLocale.localizedString(forLanguageCode: code) ?? title
                let value = (code, title.capitalized, subtitle.capitalized)
                if code == interfaceLanguageCode {
                    languages.insert(value, at: 0)
                } else {
                    languages.append(value)
                }
            }
        }
        data = languages
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.reuseId) else { return UITableViewCell() }
        
        cell.textLabel?.text = data[indexPath.row].title
        return cell
    }
}

extension SearchViewController: UISearchControllerDelegate {
    func willPresentSearchController(_ searchController: UISearchController) {
        // 🔍图标恢复原始偏移量
        searchController.searchBar.setPositionAdjustment(UIOffset.zero, for: .search)
    }
    
    func willDismissSearchController(_ searchController: UISearchController) {
        // 🔍图标修改偏移量，显示在搜索框中间位置
        let offsetX = ((kScreenWidth - 16) - (20.5 + 4 + 54.5)) / 2 - 6
        searchController.searchBar.setPositionAdjustment(UIOffset(horizontal: offsetX, vertical: 0), for: .search)
    }
}


// MARK: - 搜索结果展示界面
class SearchResultViewController: HEViewController, UITableViewDataSource, UITableViewDelegate {
    var searchSource: [(code: String, title: String, localizedTitle: String)] = []
    private var resultData: [(code: String, title: String, localizedTitle: String)] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .cyan
        
        self.view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView.init(frame: self.view.bounds, style: .plain)
        tableView.backgroundColor = .white
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: UITableViewCell.reuseId)
        tableView.rowHeight = 45
        tableView.dataSource = self
        tableView.delegate = self
        return tableView
    }()
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return resultData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.reuseId) else { return UITableViewCell() }
        
        cell.textLabel?.text = resultData[indexPath.row].title
        return cell
    }
}

extension SearchResultViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        // 如果想展示searchController.searchResultsController?.view，需要手动控制
        //searchController.searchResultsController?.view.isHidden = false
        
        guard let text = searchController.searchBar.text, text.count > 0 else {
            tableView.isHidden = true
            return
        }
        
        resultData = searchSource.filter { (language) -> Bool in
            language.code.hasPrefix(text) || language.title.hasPrefix(text) || language.localizedTitle.hasPrefix(text)
        }
        
        tableView.isHidden = false
        tableView.reloadData()
    }
}

public var supportedTranslationLanguages = [
    "en",
    "zh",
    "af",
    "sq",
    "am",
    "ar",
    "hy",
    "az",
    "eu",
    "be",
    "bn",
    "bs",
    "bg",
    "ca",
    "ceb",
    "co",
    "hr",
    "cs",
    "da",
    "nl",
    "eo",
    "et",
    "fi",
    "fr",
    "fy",
    "gl",
    "ka",
    "de",
    "el",
    "gu",
    "ht",
    "ha",
    "haw",
    "he",
    "hi",
    "hmn",
    "hu",
    "is",
    "ig",
    "id",
    "ga",
    "it",
    "ja",
    "jv",
    "kn",
    "kk",
    "km",
    "rw",
    "ko",
    "ku",
    "ky",
    "lo",
    "lv",
    "lt",
    "lb",
    "mk",
    "mg",
    "ms",
    "ml",
    "mt",
    "mi",
    "mr",
    "mn",
    "my",
    "ne",
    "no",
    "ny",
    "or",
    "ps",
    "fa",
    "pl",
    "pt",
    "pa",
    "ro",
    "ru",
    "sm",
    "gd",
    "sr",
    "st",
    "sn",
    "sd",
    "si",
    "sk",
    "sl",
    "so",
    "es",
    "su",
    "sw",
    "sv",
    "tl",
    "tg",
    "ta",
    "tt",
    "te",
    "th",
    "tr",
    "tk",
    "uk",
    "ur",
    "ug",
    "uz",
    "vi",
    "cy",
    "xh",
    "yi",
    "yo",
    "zu"
]

public var popularTranslationLanguages = [
    "en",
    "ar",
    "zh",
    "fr",
    "de",
    "it",
    "ja",
    "ko",
    "pt",
    "ru",
    "es",
    "uk"
]

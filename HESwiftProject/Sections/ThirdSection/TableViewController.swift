//
//  TableViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/3/19.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

/**
 基本设置
 tableView.estimatedRowHeight = 0
 tableView.estimatedSectionHeaderHeight = 0
 tableView.estimatedSectionFooterHeight = 0
 
 ----- plain模式 -----
 默认每个Section之间没有间距
 
 header的高度
 仅由 `tableView(_ tableView: UITableView, heightForHeaderInSection section: Int)` 决定，当header的值>0时，header的上面会有一个22.0高度的间距
 
 footer的高度
 仅由 `tableView(_ tableView: UITableView, heightForFooterInSection section: Int)` 决定
 ----------------
 
 
 ----- grouped模式 -----
 header的高度
 `tableView(_ tableView: UITableView, heightForHeaderInSection section: Int)` 必须设置一个>0的有效值，否则Section上面会多出一个额外的间距（第一个Section是35，其他Section是17.5），如果想实现header.height==0的效果可以设置返回0.01
 
 footer的高度
 需要
 `tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat` 或者
 `tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView?`
 这两个方法至少一个返回有效值（> 0 或 != nil），否则Section下面会多出一个额外的17.5d的间距，如果想实现footer.height==0的效果可以设置`heightForFooterInSection`返回0.01
 
 tableView.style == .grouped 时底部多出一个高度20的空白
 1、可通过设置一个高度0.01的tableFooterView来消除空白 （推荐做法）
 tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 0.01))
 2、设置contentInset
 tableView.contentInset = UIEdgeInsetsMake(0, 0, -20, 0)
 ----------------
 
 
 ----- insetGrouped模式 -----
 
 ----------------
 
 */

class TableViewController: HEViewController {
    
    private var data: [TableViewController.SectionType] = [.one, .two, .three]
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView.init(frame: self.view.bounds, style: .grouped)
        tableView.backgroundColor = .cyan.withAlphaComponent(0.2)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: UITableViewCell.reuseId)
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: UITableViewHeaderFooterView.reuseId)
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = 45
        tableView.dataSource = self
        tableView.delegate = self
        if tableView.style == .grouped {
            tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.view.bounds.width, height: 0.01))
        }
        return tableView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension TableViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        data.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        data[section].itemCount
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.reuseId) else { return UITableViewCell() }
        cell.contentView.backgroundColor = .lightGray
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        data[section].headerHeight
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let view = tableView.dequeueReusableHeaderFooterView(withIdentifier: UITableViewHeaderFooterView.reuseId) else {
            return nil
        }
        view.contentView.backgroundColor = .red.withAlphaComponent(0.3)
        return view
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        data[section].footerHeight
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard let view = tableView.dequeueReusableHeaderFooterView(withIdentifier: UITableViewHeaderFooterView.reuseId) else {
            return nil
        }
        view.contentView.backgroundColor = .orange.withAlphaComponent(0.3)
        return view
    }
}

extension TableViewController {
    enum SectionType {
        case one
        case two
        case three
        
        var headerText: String? {
            switch self {
            case .one:
                "One"
            case .two:
                "Two"
            default:
                nil
            }
        }
        
        var headerHeight: CGFloat {
            if let _ = self.headerText {
                24.0
            } else {
                0.01
            }
        }
        
        var footerText: String? {
            switch self {
            case .two:
                "Two Footer"
            case .three:
                "Three Footer"
            default:
                nil
            }
        }
        
        var footerHeight: CGFloat {
            if let _ = self.footerText {
                12.0
            } else {
                0.01
            }
        }
        
        var itemCount: Int {
            10
        }
    }
}

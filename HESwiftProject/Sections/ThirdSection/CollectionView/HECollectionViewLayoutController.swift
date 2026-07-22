//
//  HECollectionViewLayoutController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/15.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class HECollectionViewLayoutController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(tableView)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        self.tableView.frame = self.view.bounds
    }
    
    private let cellId = "CellID"
    private lazy var tableView: UITableView = {
        let tableView = UITableView.init(frame: self.view.bounds, style: .plain)
        tableView.backgroundColor = .white
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellId)
        tableView.rowHeight = 45
        tableView.dataSource = self
        tableView.delegate = self
        return tableView
    }()
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension HECollectionViewLayoutController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: cellId) else { return UITableViewCell() }
        
        switch indexPath.row {
        case 0:
            cell.textLabel?.text = "动态更新ItemSize"
        case 1:
            cell.textLabel?.text = "不同Section配置不同的ItemSize"
        case 2:
            cell.textLabel?.text = "瀑布流"
        case 3:
            cell.textLabel?.text = "标签布局"
        default:
            cell.textLabel?.text = "空"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch indexPath.row {
        case 0:
            self.navigationController?.pushViewController(HEDynamicItemSizeController(), animated: true)
        case 1:
            self.navigationController?.pushViewController(HEMultiItemSizeViewController(), animated: true)
        case 2:
            self.navigationController?.pushViewController(HEWaterFallViewController(), animated: true)
        case 3:
            self.navigationController?.pushViewController(HELabelLayoutController(), animated: true)
        default:
            break
        }
    }
}

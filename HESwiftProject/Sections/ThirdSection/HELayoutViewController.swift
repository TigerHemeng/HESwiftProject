//
//  HELayoutViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HELayoutViewController: HEViewController {
    final private let data: [HELayoutViewController.ItemType] = [.photoBrowser, .collectionView, .uiSearchController, .tableView, .nestedScrollView, .videoFeedView, .test]

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.removeNavBarBackButton()
        self.view.backgroundColor = .systemYellow
        self.view.addSubview(tableView)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        self.tableView.frame = self.view.bounds
    }
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView.init(frame: self.view.bounds, style: .plain)
        tableView.backgroundColor = .white
        //tableView.register(UITableViewCell.self, forCellReuseIdentifier: UITableViewCell.reuseId)
        tableView.register(cellType: UITableViewCell.self)
        tableView.rowHeight = 45
        tableView.dataSource = self
        tableView.delegate = self
        return tableView
    }()
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension HELayoutViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.reuseId) else { return UITableViewCell() }
        cell.textLabel?.text = data[indexPath.row].title
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        self.navigationController?.pushViewController(data[indexPath.row].routerViewController, animated: true)
    }
}

extension HELayoutViewController {
    enum ItemType {
        case collectionView
        case photoBrowser
        case uiSearchController
        case tableView
        case nestedScrollView
        case videoFeedView
        case test
        
        var title: String {
            switch self {
            case .collectionView:
                "CollectionView布局合集"
            case .photoBrowser:
                "图片放大浏览器"
            case .uiSearchController:
                "UISearchController"
            case .tableView:
                "UITableViewController"
            case .nestedScrollView:
                "NestedScrollView"
            case .videoFeedView:
                "VideoFeedView"
            case .test:
                "test"
            }
        }
        
        var routerViewController: UIViewController {
            switch self {
            case .photoBrowser:
                HEImageListViewController()
            case .collectionView:
                HECollectionViewLayoutController()
            case .uiSearchController:
                SearchViewController()
            case .tableView:
                TableViewController()
            case .nestedScrollView:
                NestedScrollViewController()
            case .videoFeedView:
                TableViewPageController()
            case .test:
                HETestViewController2()
            }
        }
    }
}

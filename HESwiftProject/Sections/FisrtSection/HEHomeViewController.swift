//
//  HEHomeViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HEHomeViewController: HEViewController, UITableViewDataSource, UITableViewDelegate {
    
    private var data: [HEHomeViewController.ItemType] = [.structPointer, .videoPreload, .OpenGL, .zoomVC, .parseHTML, .textToAudio, .impactFeedback, .GCD, .storage, .combine]
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.removeNavBarBackButton()
        self.view.backgroundColor = .lightGray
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
    
    
    //MARK: - UITableViewDataSource & UITableViewDelegate
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return data.count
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

extension HEHomeViewController {
    enum ItemType {
        case structPointer
        case videoPreload
        case OpenGL
        case zoomVC
        case parseHTML
        case textToAudio
        case impactFeedback
        case GCD
        case storage
        case combine
        case test
        
        var title: String {
            switch self {
            case .structPointer:
                "swift操作结构体指针"
            case .videoPreload:
                "视频列表（预加载）"
            case .OpenGL:
                "OpenGL视频合成"
            case .zoomVC:
                "基于锚点的缩放"
            case .parseHTML:
                "解析HTML"
            case .textToAudio:
                "系统的文字转语音"
            case .impactFeedback:
                "震动反馈"
            case .GCD:
                "GCD"
            case .storage:
                "本地存储"
            case .combine:
                "Combine"
            case .test:
                "test"
            }
        }
        
        var routerViewController: UIViewController {
            switch self {
            case .structPointer:
                HEStructPointerVC()
            case .videoPreload:
                HEPlayerListViewController()
            case .OpenGL:
                HPVideoEditPreviewVC()
            case .zoomVC:
                HEZoomViewController()
            case .parseHTML:
                HEParseHTMLViewController()
            case .textToAudio:
                SpeechSynthesizerViewController()
            case .impactFeedback:
                ImpactFeedbackViewController()
            case .GCD:
                GCDViewController()
            case .storage:
                StorageViewController()
            case .combine:
                CombineController()
            case .test:
                HETesViewController()
            }
        }
    }
}

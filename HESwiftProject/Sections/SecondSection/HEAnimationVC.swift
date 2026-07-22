//
//  HEAnimationVC.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HEAnimationVC: HEViewController, UITableViewDataSource, UITableViewDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        self.removeNavBarBackButton()
        self.view.backgroundColor = .systemPink
        self.view.addSubview(tableView)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        self.tableView.frame = self.view.bounds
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
        return 20
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UITableViewCell.reuseId) else { return UITableViewCell() }
        
        switch indexPath.row {
        case 0:
            cell.textLabel?.text = "CATiledLayer加载超大高清图"
        case 1:
            cell.textLabel?.text = "CIFilter滤镜效果"
        case 2:
            cell.textLabel?.text = "UIGraphicsImageRenderer绘制"
        case 3:
            cell.textLabel?.text = "CABasicAnimation"
        case 4:
            cell.textLabel?.text = "UIShapeLayer+UIBezierPath"
        case 5:
            cell.textLabel?.text = "UIShapeLayer绘制"
        case 6:
            cell.textLabel?.text = "物体漂浮碰撞动画"
        case 7:
            cell.textLabel?.text = "MetalRender"
        case 8:
            cell.textLabel?.text = "LiquidAnimation"
        default:
            cell.textLabel?.text = "空"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch indexPath.row {
        case 0:
            self.navigationController?.pushViewController(HEShowLargeImageVC.init(), animated: true)
        case 1:
            self.navigationController?.pushViewController(HEFilterViewController(), animated: true)
        case 2:
            self.navigationController?.pushViewController(UIGraphicsImageRendererVC(), animated: true)
        case 3:
            self.navigationController?.pushViewController(CAAnimationViewController(), animated: true)
        case 4:
            self.navigationController?.pushViewController(CAShapeLayerViewController(), animated: true)
        case 5:
            self.navigationController?.pushViewController(CAShapeLayerChartController(), animated: true)
        case 6:
            self.navigationController?.pushViewController(ObjectCollideViewController(), animated: true)
        case 7:
            self.navigationController?.pushViewController(MetalController(), animated: true)
        case 8:
            self.navigationController?.pushViewController(HELiquidAnimationController(), animated: true)
        default:
            break
        }
    }
}

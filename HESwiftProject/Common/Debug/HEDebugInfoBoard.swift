//
//  HEDebugInfoBoard.swift
//  hapi
//
//  Created by HeMeng on 2020/6/28.
//  Copyright © 2020 youxi. All rights reserved.
//

import UIKit

class HEDebugInfoBoard: NSObject {
    fileprivate var debugInfoArr: [String] = []
    private var isOpenDebug = false
    private lazy var debugButton = HEDebugButton.init(frame: CGRect.init(x: 200, y: 40, width: 60, height: 60))
    //闭包(Block)
//    typealias BackBlock = (String, Int) -> Void
//    var backBlock: BackBlock?
    
    
    public static let shared: HEDebugInfoBoard = {
        let instance = HEDebugInfoBoard()
        return instance;
    }()
    
    public func showOrHiddenDebugButton() {
        isOpenDebug = UserDefaults.standard.bool(forKey: "isOpenDebugBoard")
        if isOpenDebug {
            debugButton.setupSubviews()
            debugButton.isHidden = false
            UIApplication.shared.keyWindow?.addSubview(debugButton)
        } else {
            debugButton.removeSubviews()
            debugButton.isHidden = true
            debugButton.removeFromSuperview()
        }
    }
    
    @objc func inputDebugInfo(_ info: String) {
        guard self.isOpenDebug else { return }
        
        DispatchQueue.main.async {
            if self.debugInfoArr.count >= 500 {
                self.debugInfoArr.removeSubrange(0..<200)
            }
            self.debugInfoArr.append(info)
            
            self.debugButton.updateTableView()
        }
    }
    
}



class HEDebugButton: UIView {
    private var fpsLabel: HEFPSLabel?
    private var memoryLabel: UILabel?
    private var cpuLabel: UILabel?
    private var timer: Timer?
    
    private let CellID = "DebugCellID"
    
    private lazy var debugTableView: UITableView = {
        let tableView = UITableView.init(frame: CGRect.init(x: 0, y: 100, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height*0.5), style: .plain)
        tableView.backgroundColor = UIColor.init(white: 0, alpha: 0.5)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: CellID)
        tableView.rowHeight = 16
        tableView.isHidden = true
        tableView.dataSource = self
        return tableView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = UIColor.init(white: 0, alpha: 0.6)
        self.layer.cornerRadius = 30
        self.isUserInteractionEnabled = true
        
        let tapGes = UITapGestureRecognizer.init(target: self, action: #selector(doubleClick))
        tapGes.numberOfTapsRequired = 2
        self.addGestureRecognizer(tapGes)
        
        self.isHidden = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func doubleClick() {
        if debugTableView.isHidden {
            debugTableView.isHidden = false
            UIApplication.shared.keyWindow?.insertSubview(debugTableView, belowSubview: self)
            debugTableView.reloadData()
        } else {
            debugTableView.isHidden = true
            debugTableView.removeFromSuperview()
        }
    }
    
    func setupSubviews() {
        fpsLabel = HEFPSLabel.init(frame: CGRect.init(x: 0, y: 7, width: self.bounds.size.width, height: 15))
        self.addSubview(fpsLabel!)
        
        memoryLabel = UILabel.init(frame: CGRect.init(x: 0, y: 22, width: self.bounds.size.width, height: 15))
        memoryLabel?.font = UIFont.systemFont(ofSize: 10)
        memoryLabel?.textAlignment = .center
        memoryLabel?.textColor = .white
        self.addSubview(memoryLabel!)

        cpuLabel = UILabel.init(frame: CGRect.init(x: 0, y: 37, width: self.bounds.size.width, height: 15))
        cpuLabel?.font = UIFont.systemFont(ofSize: 10)
        cpuLabel?.textAlignment = .center
        cpuLabel?.textColor = .white
        self.addSubview(cpuLabel!)

        timer = Timer.init(timeInterval: 2, target: self, selector: #selector(timerAction), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .common)
    }
    
    fileprivate func removeSubviews() {
        timer?.invalidate()
        timer = nil
        
        fpsLabel?.stopLink()
        fpsLabel?.removeFromSuperview()
        fpsLabel = nil
        
        memoryLabel?.removeFromSuperview()
        memoryLabel = nil
        
        cpuLabel?.removeFromSuperview()
        cpuLabel = nil
    }
    
    @objc private func timerAction() {
        memoryLabel?.text = String.init(format: "%.1fMB", HESystemUtils.getCurrentProcessUsedMemory())
        cpuLabel?.text = String.init(format: "cpu: %.1f%%", HESystemUtils.cpuUsage())
    }
    
    fileprivate func updateTableView() {
        if !debugTableView.isHidden {
            debugTableView.insertRows(at: [IndexPath.init(row: HEDebugInfoBoard.shared.debugInfoArr.count-1, section: 0)], with: .none)
        }
    }
}


extension HEDebugButton: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return HEDebugInfoBoard.shared.debugInfoArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellID)
        cell?.backgroundColor = .clear
        cell?.contentView.backgroundColor = .clear
        cell?.textLabel?.backgroundColor = .clear
        cell?.textLabel?.text = HEDebugInfoBoard.shared.debugInfoArr[indexPath.row]
        cell?.textLabel?.textColor = .white
        cell?.textLabel?.font = UIFont.systemFont(ofSize: 10)
        return cell!
    }
}


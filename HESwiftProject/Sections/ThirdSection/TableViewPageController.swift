//
//  TableViewPageController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/6/6.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class TableViewPageController: HEViewController {
    let tableView = TRVideoTableView(frame: .zero, style: .plain)
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = .black
        let tableViewHeight = kScreenHeight - kNavBarHeight
        
        tableView.contentHeight = tableViewHeight
        //self.tableView.rowHeight = tableViewHeight
        //提前预加载两个cell
        tableView.frame = CGRect.init(x: 0, y: 0, width: kScreenWidth, height: tableViewHeight * 3)
        tableView.contentInset = UIEdgeInsets.init(top: 0, left: 0, bottom: tableViewHeight * 2, right: 0)
        self.view.addSubview(tableView)
    }
}

class TRVideoTableView: UITableView {
    var contentHeight: CGFloat = 0
    var dataArray: [Int] = [1,2,3,4,5,6,7,8,9]
    
    //自己实现tableView的isPagingEnabled效果
    private lazy var isTriggerDown = false //记录单次手指拖动期间，是否有向下的趋势
    private lazy var isTriggerUp = false //记录单次手指拖动期间，是否有向上的趋势
    private lazy var lastContentOffsetY: CGFloat = 0
    private lazy var hasShowMaxIndex = -1
    private lazy var currentIndex = 0 {
        willSet {
            if newValue != currentIndex {
                
            }
        }
        didSet {
            guard self.dataArray.count > 0 else { return }
            
            
//            self.panGestureRecognizer.isEnabled = false//UITableView禁止响应其他滑动手势
//            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseOut) {
//                self.scrollToRow(at: IndexPath.init(row: self.currentIndex, section: 0), at: .middle, animated: false)
//            } completion: { (isFinshed) in
//                //self.timelineRecording()
//                //self.lastIndexTimestamp = Int(Date().timeIntervalSince1970 * 1000)
//                self.panGestureRecognizer.isEnabled = true
//                //self.reloadPreloadPlayerDic(currentIndex: self.currentIndex)
//            }
            
            
            //self.scrollToRow(at: IndexPath.init(row: self.currentIndex, section: 0), at: .top, animated: true)
            
            self.panGestureRecognizer.isEnabled = false//UITableView禁止响应其他滑动手势
            self.setContentOffset(CGPoint(x: self.contentOffset.x, y: self.contentHeight * CGFloat(self.currentIndex)), animated: true)
            
        }
    }

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        
        self.backgroundColor = .clear
        self.register(TRVideoTableViewCell.self, forCellReuseIdentifier: TRVideoTableViewCell.reuseId)
        self.dataSource = self
        self.delegate = self
        self.separatorStyle = .none
        self.showsVerticalScrollIndicator = false
        
        self.contentInsetAdjustmentBehavior = UIScrollView.ContentInsetAdjustmentBehavior.never
        self.estimatedRowHeight = 0
        self.estimatedSectionHeaderHeight = 0
        self.estimatedSectionFooterHeight = 0
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
}

extension TRVideoTableView: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.dataArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TRVideoTableViewCell.reuseId) as? TRVideoTableViewCell else { return UITableViewCell() }
        cell.configCell(model: self.dataArray[indexPath.row])
        return cell
    }
    
}

extension TRVideoTableView: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        self.contentHeight
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    func scrollViewShouldScrollToTop(_ scrollView: UIScrollView) -> Bool {
        return false//禁止点击状态栏返回顶部
    }
    
    func scrollViewDidScrollToTop(_ scrollView: UIScrollView) {
        currentIndex = 0
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        lastContentOffsetY = scrollView.contentOffset.y
        isTriggerUp = false
        isTriggerDown = false
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        guard dataArray.count > 0 else { return }
        
        DispatchQueue.main.async {//一定显式加在主线程中
            if self.isTriggerUp && !self.isTriggerDown {//拖拽过程中只有上拉，则直接滑动到下一个cell
                self.currentIndex = min(self.currentIndex + 1, self.dataArray.count - 1)
            } else if !self.isTriggerUp && self.isTriggerDown {//拖拽过程中只有下拉，则直接滑动到上一个cell
                self.currentIndex = max(self.currentIndex - 1, 0)
            } else {//根据偏移量决定滑动到哪个cell
                self.currentIndex = Int(scrollView.contentOffset.y / self.contentHeight + (scrollView.contentOffset.y.truncatingRemainder(dividingBy: self.contentHeight) > (self.contentHeight / 2) ? 1 : 0))
            }
        }
        
//        if !decelerate {
//            //手指控制直接停止
//            let dragToDragStop = scrollView.isTracking && !scrollView.isDragging && !scrollView.isDecelerating;
//            if (dragToDragStop) {
//                debugPrint("手指控制直接停止")
//            }
//        }
        
        if scrollView.contentSize.height - scrollView.contentOffset.y < contentHeight {//已经滑到底了
            // 获取数据？
        }
        
    }
     
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView.isTracking {//在手指拖拽过程中
            if scrollView.contentOffset.y > lastContentOffsetY {//上拉
                isTriggerUp = true
            } else if scrollView.contentOffset.y < lastContentOffsetY {//下拉
                isTriggerDown = true
            }
            lastContentOffsetY = scrollView.contentOffset.y
        }
    }
    
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        scrollView.panGestureRecognizer.isEnabled = true
    }
}

class TRVideoTableViewCell: UITableViewCell {
    private let titleLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        self.contentView.addSubview(self.titleLabel)
        self.titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        let colorView = UIView()
        colorView.backgroundColor = .red
        self.contentView.addSubview(colorView)
        colorView.snp.makeConstraints { make in
            make.leading.bottom.trailing.equalToSuperview()
            make.height.equalTo(80)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configCell(model: Int) {
        self.contentView.backgroundColor = .lightGray
        self.titleLabel.text = "\(model)"
        self.titleLabel.textColor = .white
    }
}

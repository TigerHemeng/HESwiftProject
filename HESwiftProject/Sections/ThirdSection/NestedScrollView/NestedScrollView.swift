//
//  NestedScrollView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/8.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class NestedScrollView: UIScrollView {
    var canParentViewScroll = true
    var canChildViewScroll = false
    var mainScrollContentY: CGFloat = 0
    
    private(set) var currentChildScrollView: UIScrollView?
    static let maxOffsetY = 200.0
    private var children: [UIScrollView] = []
    
    private var contactLabelHeaderArray = ["默认", "朋友", "工作", "同学"]
    private var contactLabelDataArray = [["111", "222"], ["333"], [], ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15"]]
    private var contactLabelUnfoldArray = [false, false, false, false]
    
    private lazy var headerView: UIView = {
        let headerView = UIView()
        headerView.backgroundColor = .orange
        return headerView
    }()
    
    private lazy var segmentedTitleView: NestedSegmentedTitleView = {
        let segmentedTitleView = NestedSegmentedTitleView.init(frame: CGRect(x: 0, y: self.headerView.frame.maxY, width: self.bounds.width, height: 42), titles: ["标记用户", "联系人"]) { [weak self] index in
            guard let self = self else { return }
            self.horizontalContainerScrollView.contentOffset.x = self.horizontalContainerScrollView.bounds.width * CGFloat(index)
        }
        return segmentedTitleView
    }()
    
    private lazy var horizontalContainerScrollView: NestedHorizontalContainerScrollView = {
        let horizontalContainerScrollView = NestedHorizontalContainerScrollView.init { [weak self] progress, index in
            guard let self = self else { return }
            self.segmentedTitleView.updateSliderProgress(progress)
            self.segmentedTitleView.updateSelectedButtonWithIndex(index)
        }

        horizontalContainerScrollView.bounces = false
        horizontalContainerScrollView.backgroundColor = .clear
        horizontalContainerScrollView.isPagingEnabled = true
        horizontalContainerScrollView.showsHorizontalScrollIndicator = false
        horizontalContainerScrollView.contentInsetAdjustmentBehavior = .never
        return horizontalContainerScrollView
    }()
    
    // 联系人折叠列表 https://blog.csdn.net/Forever_wj/article/details/107407277
    private var availableCheckbox = false
    private var checkboxSelectedDic: [IndexPath: Bool] = [:]
    private lazy var contactLabelTableView: NestedTableView = {
        let tableView = NestedTableView(frame: .zero, style: .grouped)
        tableView.register(ContactLabelHeaderView.self, forHeaderFooterViewReuseIdentifier: ContactLabelHeaderView.reuseId)
        tableView.register(ContactLabelTableViewCell.self, forCellReuseIdentifier: ContactLabelTableViewCell.reuseId)
        tableView.separatorStyle = .none
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = 54
        tableView.dataSource = self
        tableView.delegate = self
        tableView.bounces = false
        return tableView
    }()
    
    private lazy var contactListTableView: NestedTableView = {
        let tableView = NestedTableView(frame: .zero, style: .grouped)
        tableView.register(ContactSortedHeaderView.self, forHeaderFooterViewReuseIdentifier: ContactSortedHeaderView.reuseId)
        tableView.register(ContactTableViewCell.self, forCellReuseIdentifier: ContactTableViewCell.reuseId)
        tableView.separatorStyle = .none
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = 54
        tableView.dataSource = self
        tableView.delegate = self
        tableView.bounces = false
        return tableView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        self.backgroundColor = .clear
        self.contentInsetAdjustmentBehavior = .never
        self.showsVerticalScrollIndicator = false
        self.delegate = self
        
        self.addSubview(self.headerView)
        self.headerView.frame = CGRect(x: 0, y: 0, width: self.bounds.width, height: 200)
        
        self.addSubview(self.segmentedTitleView)
        
        self.addSubview(self.horizontalContainerScrollView)
        let horContainerScrollViewHeight = kScreenHeight - kNavBarHeight - self.segmentedTitleView.frame.height
        self.horizontalContainerScrollView.frame = CGRect(x: 0, y: self.segmentedTitleView.frame.maxY, width: self.bounds.width, height: horContainerScrollViewHeight)
        self.horizontalContainerScrollView.contentSize = CGSize.init(width: self.bounds.size.width * 2, height: horContainerScrollViewHeight)
        
        self.contactLabelTableView.frame = CGRect(x: 0, y: 0, width: self.horizontalContainerScrollView.bounds.width, height: self.horizontalContainerScrollView.bounds.height)
        self.contactLabelTableView.tableHeaderView = ContactLabelTableHeaderView.init(frame: CGRect(x: 0, y: 0, width: self.bounds.width, height: 24), text: "展示您手动标记的用户", closeBlock: {
            self.contactLabelTableView.tableHeaderView = nil
        })
        // 消除底部多出的空白高度
        self.contactLabelTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.contactLabelTableView.bounds.width, height: 0.01))
        self.horizontalContainerScrollView.addSubview(self.contactLabelTableView)
        
        self.contactListTableView.frame = CGRect(x: horizontalContainerScrollView.bounds.width, y: 0, width: horizontalContainerScrollView.bounds.width, height: horizontalContainerScrollView.bounds.height)
        self.contactListTableView.tableHeaderView = ContactLabelTableHeaderView.init(frame: CGRect(x: 0, y: 0, width: self.bounds.width, height: 24), text: "展示Telegram联系人", closeBlock: {
            self.contactListTableView.tableHeaderView = nil
        })
        self.contactListTableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: self.contactListTableView.bounds.width, height: 0.01))
        self.horizontalContainerScrollView.addSubview(self.contactListTableView)
        
        self.children.append(self.contactLabelTableView)
        self.children.append(self.contactListTableView)
    }
    
    func updatePresentationData() {
        self.backgroundColor = .white
        self.segmentedTitleView.updatePresentationData()
        self.contactLabelTableView.reloadData()
        self.contactListTableView.reloadData()
    }
    
    private func longPressFeedback() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}

// MARK: - UIGestureRecognizerDelegate
extension NestedScrollView: UIGestureRecognizerDelegate {
    /// 这是实现手势穿透的关键代码。
    /// 返回 YES 允许两者同时识别。 默认实现返回 NO（默认情况下不能同时识别两个手势）
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        //NSLog("gestureRecognizer \(otherGestureRecognizer.view)")
        if let view = otherGestureRecognizer.view, view.isKind(of: UITableView.self) {
            self.currentChildScrollView = view as! UIScrollView
            return true
        }
        return false
    }
}

// MARK: - UIScrollViewDelegate
extension NestedScrollView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        //NSLog("scrollView = \(scrollView)")
//        NSLog("mainOffset = \(self.nestedScrollView.contentOffset.y), \(self.nestedScrollView.currentChildScrollView?.contentOffset.y)")
        
//        if scrollView.contentOffset.y < NestedScrollView.maxOffsetY {
//            if (self.nestedScrollView.currentChildScrollView?.contentOffset.y ?? 0) > 0 {
//                scrollView.contentOffset.y = NestedScrollView.maxOffsetY
//            } else {
//                self.nestedScrollView.currentChildScrollView?.contentOffset.y = 0
//            }
//        } else {
//            scrollView.contentOffset.y = NestedScrollView.maxOffsetY
//        }
        
        
//        let rootScrollView = self.nestedScrollView
//        let headerStickyHeight = NestedScrollView.maxOffsetY
//        if scrollView == rootScrollView {
//            if !canParentViewScroll {
//                rootScrollView.contentOffset.y = headerStickyHeight // point A
//                canChildViewScroll = true
//            } else if scrollView.contentOffset.y >= headerStickyHeight {
//                rootScrollView.contentOffset.y = headerStickyHeight
//                canParentViewScroll = false
//                canChildViewScroll = true
//            }
//        } else {
//            if !canChildViewScroll {
//                self.nestedScrollView.currentChildScrollView?.contentOffset.y = 0 // point B
//            } else if scrollView.contentOffset.y <= 0 {
//                canChildViewScroll = false
//                canParentViewScroll = true
//            }
//        }
        
        // https://www.jianshu.com/p/d0a2e5f9c4e7
        if scrollView == self {
            if scrollView.contentOffset.y > NestedScrollView.maxOffsetY {
                scrollView.contentOffset.y = NestedScrollView.maxOffsetY
            } else if scrollView.contentOffset.y < 0 {
                scrollView.contentOffset.y = 0
            }
        } else if scrollView.isKind(of: UITableView.self) {
            let qctv = scrollView as! NestedTableView
            //判断向上滑动还是向下滑动
            if scrollView.contentOffset.y - qctv.tableY > 0 {//向上
                //_main_scrollView就是我的外层主ScrollView，当它小于116或者大于0的时候，这时候还在向上滑动就说明在移动它，这时候禁止内部ScrollView滚动，一直设置内部ScrollView的Y轴为最后一次记录的Y轴，以禁止它的滚动。
                if self.contentOffset.y < NestedScrollView.maxOffsetY && scrollView.contentOffset.y > 0 {
                    scrollView.contentOffset.y = qctv.tableY
                }
                self.mainScrollContentY = self.contentOffset.y
            } else if scrollView.contentOffset.y - qctv.tableY < 0 {//向下
                if (scrollView.contentOffset.y>=0) {
                    self.contentOffset.y = self.mainScrollContentY
                } else if (self.contentOffset.y>0) {
                    scrollView.contentOffset.y = 0
                }
                self.mainScrollContentY = self.contentOffset.y
            }
            qctv.tableY = scrollView.contentOffset.y
        }
    }
}

// MARK: - UITableViewDelegate & UITableViewDataSource
extension NestedScrollView: UITableViewDelegate, UITableViewDataSource {
    // UITableViewDataSource
    func numberOfSections(in tableView: UITableView) -> Int {
        if tableView == self.contactLabelTableView {
            return self.contactLabelDataArray.count
        } else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.contactLabelTableView {
            return self.contactLabelUnfoldArray[section] ? self.contactLabelDataArray[section].count : 0
        } else {
            return 30
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.contactLabelTableView {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: ContactLabelTableViewCell.reuseId) as? ContactLabelTableViewCell else { return UITableViewCell() }
            cell.longPressBlock = { [weak self] in
                guard let self = self else { return }
                if self.availableCheckbox { return }
                
                self.availableCheckbox = true
                self.checkboxSelectedDic.removeAll()
                self.contactLabelTableView.reloadData()
                self.longPressFeedback()
            }
            cell.configCell(text: self.contactLabelDataArray[indexPath.section][indexPath.row], availableCheckbox: self.availableCheckbox, selected: self.checkboxSelectedDic[indexPath] ?? false)
            cell.updatePresentationData()
            return cell
        }
        
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ContactTableViewCell.reuseId) as? ContactTableViewCell else { return UITableViewCell() }
        cell.configCell(title: "\(indexPath.row)")
        cell.updatePresentationData()
        return cell
    }
    
    // UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if tableView == self.contactLabelTableView {
            if self.availableCheckbox {
                var newSelected: Bool
                if let selected = self.checkboxSelectedDic[indexPath] {
                    newSelected = !selected
                } else {
                    newSelected = true
                }
                self.checkboxSelectedDic[indexPath] = newSelected
                self.contactLabelTableView.reloadRows(at: [indexPath], with: .none)
            } else {
                // TODO: - 进入聊天界面
            }
            return
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if tableView == self.contactLabelTableView {
            guard let view = tableView.dequeueReusableHeaderFooterView(withIdentifier: ContactLabelHeaderView.reuseId) as? ContactLabelHeaderView else {
                return nil
            }
            view.titleLabel.text = self.contactLabelHeaderArray[section] + " (\(self.contactLabelDataArray[section].count))"
            view.updatePresentationData()
            view.delegate = self
            view.section = section
            return view
        }
        
        
        guard let view = tableView.dequeueReusableHeaderFooterView(withIdentifier: ContactSortedHeaderView.reuseId) as? ContactSortedHeaderView else {
            return nil
        }
        view.titleLabel.text = "Sorted by last seen time"
        view.tapBlock = { [weak self] in
            guard let self = self else { return }
            view.titleLabel.text = "Sorted by last seen time 2"
        }
        view.updatePresentationData()
        return view
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if tableView == self.contactLabelTableView {
            return 42
        }
        return 32
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        0.01
    }
}

// MARK: - ContactLabelHeaderViewDelegate
extension NestedScrollView: ContactLabelHeaderViewDelegate {
    func headerView(_ headerView: ContactLabelHeaderView, foldOrUnfoldSection section: Int) {
        let newValue = !self.contactLabelUnfoldArray[section]
        self.contactLabelUnfoldArray[section] = newValue
        self.contactLabelTableView.reloadSections(IndexSet(integer: section), with: .none)
    }
    
    func headerViewShowManageLablAlert(_ headerView: ContactLabelHeaderView) {
        self.longPressFeedback()
    }
}

class NestedHorizontalContainerScrollView: UIScrollView, UIScrollViewDelegate {
    private var didScrollBlock: ((_ progress: Double, _ index: Int) -> Void)?
    
    init(didScrollBlock: @escaping ((_ progress: Double, _ index: Int) -> Void)) {
        super.init(frame: .zero)
        
        self.didScrollBlock = didScrollBlock
        self.delegate = self
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let index = Int(round(scrollView.contentOffset.x / scrollView.frame.size.width))
        let progress = scrollView.contentOffset.x / (scrollView.contentSize.width - scrollView.bounds.width)
        self.didScrollBlock?(progress, index)
    }
    
//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//        guard !decelerate else { return }
//        let index = Int(round(scrollView.contentOffset.x / scrollView.frame.size.width))
//        
//    }
//    
//    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
//        let index = Int(round(scrollView.contentOffset.x / scrollView.frame.size.width))
//        
//    }
}

class NestedTableView: UITableView {
    ///记录一下坐标，为了等下滑动的时候判断向上还是向下
    var tableY: CGFloat = 0
}

//
//  HELabelLayoutController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/10/19.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class HELabelLayoutController: HEViewController {
    ///计算item宽度用的label
    private var calculateLabel = UILabel.init(frame: CGRect.init(x: 0, y: 0, width: CGFloat(MAXFLOAT), height: 25))
    private let data = [
        ["apple", "banana", "orange", "milk", "egg", "noodles"],
        ["blue", "green", "pink", "white", "orange", "black", "white", "yellow", "red", "gray", "cyan"]]
    
    private let cellId = "CellId"
    private let headerId = "HeaderId"
    private lazy var collectionView: UICollectionView = {
        let layout = HECollectionViewLabelLayout()
        layout.dataSource = self
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 14
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HECollectionViewLabelCell.self, forCellWithReuseIdentifier: cellId)
        collectionView.register(UICollectionReusableView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: headerId)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(collectionView)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        collectionView.frame = self.view.bounds
    }
    
    private func scollToIndexPath(_ indexPath: IndexPath) {
        // 第一种
        self.collectionView.scrollToItem(at: indexPath, at: .top, animated: true)
        
        // 第二种，准确
        let attributes = self.collectionView.layoutAttributesForSupplementaryElement(ofKind: UICollectionView.elementKindSectionHeader, at: indexPath)
        guard var rect = attributes?.frame else { return }
        self.collectionView.setContentOffset(CGPointMake(0, rect.origin.y - 43*2), animated: true) // 43: headerHeight
        
        // 第三种
        let insets = self.collectionView.verticalScrollIndicatorInsets
        rect.size = self.collectionView.frame.size
        rect.size.height -= insets.top + insets.bottom
        let offset = (rect.origin.y + rect.size.height) - self.collectionView.contentSize.height
        if offset > 0 {
            rect = CGRectOffset(rect, 0, -offset)
        }
        self.collectionView.scrollRectToVisible(rect, animated: true)
    }
}

// MARK: - UICollectionViewDataSource & UICollectionViewDelegate
extension HELabelLayoutController: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        data[section].count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath) as? HECollectionViewLabelCell else {
            return UICollectionViewCell()
        }
        cell.interestLabel.text = data[indexPath.section][indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: headerId, for: indexPath)
            headerView.backgroundColor = .lightGray
            return headerView
        } else {
            return UICollectionReusableView.init()
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension HELabelLayoutController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize.init(width: kScreenWidth - 32 * 2, height: 46)
    }
}

// MARK: - HECollectionViewLabelLayoutDataSource
extension HELabelLayoutController: HECollectionViewLabelLayoutDataSource {
    func labelLayout(_ layout: HECollectionViewLabelLayout, itemSizeAt indexPath: IndexPath) -> CGSize {
        calculateLabel.text = data[indexPath.section][indexPath.row]
        calculateLabel.sizeToFit()
        let width = calculateLabel.frame.size.width + 16 * 2
        return CGSize(width: width, height: 34)
    }
    
    func heightForHeaderInLabelLayout(_ layout: HECollectionViewLabelLayout) -> CGFloat {
        46
    }
}


class HECollectionViewLabelCell: UICollectionViewCell {
    var interestLabel: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        interestLabel = UILabel.init()
        interestLabel.backgroundColor = .orange
        interestLabel.textColor = .white
        interestLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        interestLabel.layer.masksToBounds = true
        interestLabel.layer.cornerRadius = 17
        interestLabel.layer.borderWidth = 1
        interestLabel.layer.borderColor = UIColor.lightGray.cgColor
        interestLabel.textAlignment = .center
        self.contentView.addSubview(interestLabel)
        interestLabel.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("coder has not implement")
    }
}

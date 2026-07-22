//
//  HECollectionViewLabelLayout.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/15.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

@objc protocol HECollectionViewLabelLayoutDataSource: NSObjectProtocol {
    func labelLayout(_ layout: HECollectionViewLabelLayout, itemSizeAt indexPath: IndexPath) -> CGSize
    @objc optional func heightForHeaderInLabelLayout(_ layout: HECollectionViewLabelLayout) -> CGFloat
}

class HECollectionViewLabelLayout: UICollectionViewFlowLayout {
    weak var dataSource: HECollectionViewLabelLayoutDataSource?
    
    private let collectionViewWidth = kScreenWidth
    private var lastItemFrame = CGRect.zero
    ///记录每个sectionHeader的OriginY
    private var sectionHeaderOriginY = [Int: CGFloat]()
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attrsArry = super.layoutAttributesForElements(in: rect) else { return nil }
        HELog("rect: \(rect), count = \(attrsArry.count)")
        let sectionHeaderHeight: CGFloat = dataSource?.heightForHeaderInLabelLayout?(self) ?? 0
        
        lastItemFrame = .zero
        lastItemFrame.origin.y = sectionInset.top
        
        //attrsArry中排序顺序是 先cell再header，所以计算出每个item的frame，再决定每个header的frame
        for i in 0..<attrsArry.count {
            let currentAttr = attrsArry[i]
            HELog("i: \(i), kind: \(currentAttr.representedElementKind ?? "cell")")
            if currentAttr.representedElementKind == nil {//nil when representedElementCategory is UICollectionElementCategoryCell
                //计算每个标签的宽度
                let itemSize = dataSource?.labelLayout(self, itemSizeAt: currentAttr.indexPath) ?? CGSize(width: 0, height: 0)
                let itemWidth = itemSize.width
                let itemHeight = itemSize.height
                if currentAttr.indexPath.row == 0 {//每个分区的第一个
                    currentAttr.frame = CGRect.init(x: 0, y: lastItemFrame.maxY + sectionHeaderHeight, width: itemWidth, height: itemHeight)
                    sectionHeaderOriginY.updateValue(lastItemFrame.maxY, forKey: currentAttr.indexPath.section)
                } else {
                    let maxX = lastItemFrame.maxX + minimumInteritemSpacing + itemWidth
                    if maxX > collectionViewWidth {//宽度超出collectionView的frame需要换行
                        currentAttr.frame = CGRect.init(x: 0, y: lastItemFrame.maxY + minimumLineSpacing, width: itemWidth, height: itemHeight)
                    } else {//还在同一行
                        currentAttr.frame = CGRect.init(x: lastItemFrame.maxX + minimumInteritemSpacing, y: lastItemFrame.minY, width: itemWidth, height: itemHeight)
                    }
                }
                lastItemFrame = currentAttr.frame
                
            } else if currentAttr.representedElementKind == UICollectionView.elementKindSectionHeader {
                let originY = sectionHeaderOriginY[currentAttr.indexPath.section]
                currentAttr.frame = CGRect.init(x: 0, y: originY ?? 0, width: collectionViewWidth, height: sectionHeaderHeight)
            }
        }
        return attrsArry
    }
    
    override var collectionViewContentSize: CGSize {
        return CGSize.init(width: collectionViewWidth, height: lastItemFrame.maxY)
    }
}

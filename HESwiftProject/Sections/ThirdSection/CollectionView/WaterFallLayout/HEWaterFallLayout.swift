//
//  HEWaterFallLayout.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

protocol HEWaterFallLayoutDataSource: NSObjectProtocol {
    func numberOfColumns(in layout: HEWaterFallLayout) -> Int
    func waterFallLayout(_ layout: HEWaterFallLayout, itemHeightAt indexPath: IndexPath) -> CGFloat
}

class HEWaterFallLayout: UICollectionViewFlowLayout {
    
    weak var dataSource: HEWaterFallLayoutDataSource?
    
    // 列数
    private var columnCount: Int {
        dataSource?.numberOfColumns(in: self) ?? 2
    }
    // 布局数组
    private lazy var layoutAttributeArray: [UICollectionViewLayoutAttributes] = []
    // 高度数组
    private lazy var yArray: [CGFloat] = Array(repeating: self.sectionInset.top, count: columnCount)
    
    private var contentHeight: CGFloat = 0
    
    /// prepare中每次都是增量更新布局数组，业务上如果下拉刷新需要调用reset()
    func reset() {
        layoutAttributeArray.removeAll()
        yArray = Array(repeating: self.sectionInset.top, count: columnCount)
        contentHeight = 0
    }
    
    /*
     reload时这几个重写方法/属性的调用顺序
     prepare()
     collectionViewContentSize
     layoutAttributesForElements(in rect: CGRect)
     collectionViewContentSize
     layoutAttributesForElements(in rect: CGRect)
     collectionViewContentSize
     */
    override func prepare() {
        super.prepare()
        // 计算每个 Cell 的宽度
        let itemWidth = (collectionView!.bounds.width - sectionInset.left - sectionInset.right - minimumInteritemSpacing * CGFloat(columnCount - 1)) / CGFloat(columnCount)
        // Cell 数量
        let itemCount = collectionView!.numberOfItems(inSection: 0)
        // 最小高度索引
        var minHeightIndex = 0
        // 增量遍历 item 计算并缓存属性
        for i in layoutAttributeArray.count ..< itemCount {
            let indexPath = IndexPath(item: i, section: 0)
            let attr = UICollectionViewLayoutAttributes(forCellWith: indexPath)
            // 获取动态高度
            let itemHeight = dataSource?.waterFallLayout(self, itemHeightAt: indexPath) ?? 0
            
            // 找到高度最短的那一列
            let value = yArray.min()
            // 获取数组索引
            minHeightIndex = yArray.firstIndex(of: value!)!
            // 获取该列的 Y 坐标
            var itemY = yArray[minHeightIndex]
            // 判断是否是第一行，如果换行需要加上行间距
            if i >= columnCount {
                itemY += minimumInteritemSpacing
            }
            
            // 计算该索引的 X 坐标
            let itemX = sectionInset.left + (itemWidth + minimumInteritemSpacing) * CGFloat(minHeightIndex)
            // 赋值新的位置信息
            attr.frame = CGRect(x: itemX, y: itemY, width: itemWidth, height: CGFloat(itemHeight))
            // 缓存布局属性
            layoutAttributeArray.append(attr)
            // 更新最短高度列的数据
            yArray[minHeightIndex] = attr.frame.maxY
        }
        contentHeight = yArray.max()! + sectionInset.bottom
        
    }
    
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        // 返回相交的区域
        return layoutAttributeArray.filter {
            $0.frame.intersects(rect)
        }
    }
    
    override var collectionViewContentSize: CGSize {
        return CGSize(width: collectionView!.bounds.width, height: contentHeight)
    }
}

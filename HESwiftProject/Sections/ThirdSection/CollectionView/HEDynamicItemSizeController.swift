//
//  HEDynamicItemSizeController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/15.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class HEDynamicItemSizeController: HEViewController {
    private var countPerRow = 2
    private var itemWH: CGFloat {
        (kScreenWidth - CGFloat(countPerRow - 1) * 10.0) / CGFloat(countPerRow)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "动态更新ItemSize"
        
        let button = UIButton(type: .custom)
        button.setTitle("Update", for: .normal)
        button.setTitleColor(.blue, for: .normal)
        button.addTarget(self, action: #selector(updateItemSize), for: .touchUpInside)
        button.frame = CGRect(origin: .zero, size: CGSize(width: 44, height: 44))
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
        
        self.view.addSubview(collectionView)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        collectionView.frame = self.view.bounds
    }
    
    private let cellId: String = "CellId"
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout.init()
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        layout.itemSize = CGSize(width: itemWH, height: itemWH)
        layout.sectionInset = UIEdgeInsets.zero
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: cellId)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        return collectionView
    }()
    
    @objc private func updateItemSize() {
        if countPerRow == 2 {
            countPerRow = 4
        } else {
            countPerRow = 2
        }
        
        if let flowLayout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.itemSize = CGSizeMake(itemWH, itemWH)
        }
        collectionView.reloadData()
    }
}

extension HEDynamicItemSizeController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return countPerRow * 3
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath)
        cell.contentView.backgroundColor = UIColor.blue
        return cell
    }
}

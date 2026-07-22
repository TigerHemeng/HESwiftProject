//
//  HEMultiItemSizeViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/15.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class HEMultiItemSizeViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(collectionView)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        collectionView.frame = self.view.bounds
    }
    
    private let cellId = "CellId"
    private let footerId = "FooterId"
    private lazy var collectionView: UICollectionView = {
        let contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        let layout = UICollectionViewFlowLayout.init()
        layout.minimumLineSpacing = 14
        layout.minimumInteritemSpacing = 14
        layout.sectionInset = contentInset
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: cellId)
        collectionView.register(UICollectionReusableView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: footerId)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        return collectionView
    }()

}

extension HEMultiItemSizeViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 3
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        if section == 1 {
            return 4
        }
        return 16
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath)
        if indexPath.section == 0 {
            cell.contentView.backgroundColor = UIColor.blue
        } else if indexPath.section == 1 {
            cell.contentView.backgroundColor = UIColor.red
        } else {
            cell.contentView.backgroundColor = UIColor.orange
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionFooter {
            let footerView = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: footerId, for: indexPath)
            return footerView
        } else {
            return UICollectionReusableView.init()
        }
    }
}

extension HEMultiItemSizeViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        return CGSize(width: kScreenWidth, height: 30)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.section == 0 {
            return getItemSizeForCountPerRow(1)
        }
        if indexPath.section == 1 {
            return getItemSizeForCountPerRow(2)
        }
        return getItemSizeForCountPerRow(4)
    }
    
    private func getItemSizeForCountPerRow(_ count: Int) -> CGSize {
        let width = floor((kScreenWidth - 16.0 * 2 - 14.0 * CGFloat(count - 1)) / CGFloat(count))
        return CGSizeMake(width, width)
    }
}

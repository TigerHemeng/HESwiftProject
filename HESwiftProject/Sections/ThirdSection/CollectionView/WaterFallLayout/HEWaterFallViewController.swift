//
//  HEWaterFallViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class HEWaterFallViewController: HEViewController {
    private var colors: [UIColor] = []
    
    private let cellId = "HEWaterFallCollectionCell"
    private lazy var collectionView: UICollectionView = {
        let sectionInset = UIEdgeInsets(top: 7, left: 16, bottom: 7, right: 16)
        let layout = HEWaterFallLayout.init()
        layout.dataSource = self
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.sectionInset = sectionInset
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: self.view.bounds, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HEWaterFallCollectionCell.self, forCellWithReuseIdentifier: cellId)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = true
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(collectionView)
        loadColorsData()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        collectionView.frame = self.view.bounds
    }

    private func loadColorsData() {
        for _ in 0..<40 {
            colors.append(UIColor(red: CGFloat(arc4random_uniform(255)) / 255.0, green: CGFloat(arc4random_uniform(255)) / 255.0, blue: CGFloat(arc4random_uniform(255)) / 255.0, alpha: 1.0))
        }
        collectionView.reloadData()
    }
}

extension HEWaterFallViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return colors.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let index = indexPath.row
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath) as! HEWaterFallCollectionCell
        cell.configCell(color: colors[index], index: index)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard colors.count < 200 else { return }
        loadColorsData()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.navigationController?.pushViewController(HEViewController(), animated: true)
    }
}

extension HEWaterFallViewController: HEWaterFallLayoutDataSource {
    func numberOfColumns(in layout: HEWaterFallLayout) -> Int {
        return 3
    }
    
    func waterFallLayout(_ layout: HEWaterFallLayout, itemHeightAt indexPath: IndexPath) -> CGFloat {
        return CGFloat(CGFloat(arc4random_uniform(60)) + 100)
    }
}


class HEWaterFallCollectionCell: UICollectionViewCell {
    private lazy var colorView: UIView = {
        return UIView()
    }()
    
    private lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .lightGray
        return UILabel()
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.contentView.addSubview(colorView)
        colorView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
                
        self.contentView.addSubview(textLabel)
        textLabel.snp.makeConstraints { make in
            make.leading.equalTo(10)
            make.bottom.equalTo(-10)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configCell(color: UIColor,index: Int) {
        colorView.backgroundColor = color
        textLabel.text = "\(index)"
    }
}

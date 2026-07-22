//
//  HEImageListViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/22.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit
import Kingfisher

class HEImageListViewController: HEViewController {
    private let images: [UIImage] = [
        UIImage(named: "fuji_0.jpg")!,
        UIImage(named: "fuji_1.jpg")!
    ]
    private var thumbnails: [String] = []
    
    private let cellId = "HEImageListCell"
    private lazy var collectionView: UICollectionView = {
        let sectionInset = UIEdgeInsets(top: 7, left: 16, bottom: 7, right: 16)
        let layout = UICollectionViewFlowLayout.init()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        layout.itemSize = CGSizeMake(100, 100)
        layout.sectionInset = sectionInset
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: self.view.bounds, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(HEImageListCell.self, forCellWithReuseIdentifier: cellId)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = true
        return collectionView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        KingfisherManager.shared.cache.clearMemoryCache()
        KingfisherManager.shared.cache.clearDiskCache { [weak self] in
            //self?.thumbnails = self?.images.map({ $0 + "?x-oss-process=image/resize,w_180,h_180"}) ?? []
            self?.collectionView.reloadData()
        }
    }
}

extension HEImageListViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let index = indexPath.row
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellId, for: indexPath) as! HEImageListCell
        cell.imageView.kf.setImage(with: URL.init(string: thumbnails[index]))
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath) as! HEImageListCell
        HEPhotoBrowser.show(fromViewController: self, images: images, thumbnails: nil/*thumbnails*/, index: indexPath.row, fromView: cell.imageView) { index in
            let cell = collectionView.cellForItem(at: IndexPath(row: index, section: 0)) as! HEImageListCell
            return cell.imageView
        }
    }
}

class HEImageListCell: UICollectionViewCell {
    private(set) lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = .lightGray
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .lightGray
        return UILabel()
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

//
//  HEPhotoBrowser.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/11/6.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

protocol HEPhotoBrowserDelegate: NSObjectProtocol {
    func photoBrowserQuit(fromView: UIImageView)
    func photoBrowserScrollViewDoingDownDrag(comProprotion: CGFloat)
    func photoBrowserEndDrag()
    func photoBrowserLongPressAction(image: UIImage?)
}

class HEPhotoBrowserView: UIView {
    
    var style: HEPhotoBrowserStyle = HEPhotoBrowser.shared.style
    weak var delegate: HEPhotoBrowserDelegate?
    private var imageArray = [HEPhotoBrowserSource]()
    private var thumbnailArray: [HEPhotoBrowserSource]?
    private(set) var currentIndex = 0
    /// 自定义模态转场动画是否完成
    var presentTransitionCompleted: Bool = false {
        willSet {
            if newValue {
                for cell in collectionView.visibleCells {
                    (cell as! HEPhotoBrowserCell).updateSubviews(isShow: true)
                }
                self.updateSubviews(isShow: true)
            }
        }
    }

    private let CellID = "HEPhotoBrowserCellID"
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.addSubview(collectionView)
        self.addSubview(titleLabel)
        self.updateSubviews(isShow: false)
    }
    
//    convenience init(frame: CGRect, imagesArray: [UIImage]?, imageUrlArray: [String]?, delegate: HEPhotoBrowserDelegate?) {
//        self.init(frame: frame)
//        if let images = imagesArray {
//            self.imagesArray = images
//        }
//        if let imagesUrl = imageUrlArray {
//            self.imageUrlArray = imagesUrl
//        }
//    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private lazy var collectionView: UICollectionView = {
        let pageWidth: CGFloat = self.bounds.width + 20.0
        let layout = UICollectionViewFlowLayout.init()
        layout.itemSize = CGSize(width: pageWidth, height: self.bounds.size.height)
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = UIEdgeInsets.zero
        layout.scrollDirection = .horizontal
        let clv = UICollectionView(frame: CGRect(x: -10, y: 0, width: pageWidth, height: self.bounds.height), collectionViewLayout: layout)
        clv.dataSource = self
        clv.delegate = self
        clv.register(HEPhotoBrowserCell.self, forCellWithReuseIdentifier: CellID)
        clv.isPagingEnabled = true
        clv.backgroundColor = .clear
        clv.showsHorizontalScrollIndicator = false
        return clv
    }()
    
    private lazy var titleLabel: UILabel = {
        let titleLabel = UILabel.init(frame: CGRect.init(x: 0, y: kStatusBarHeight, width: self.bounds.size.width, height: 44))
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        titleLabel.textAlignment = .center
        return titleLabel
    }()
    
    func setImages(_ images: [HEPhotoBrowserSource], thumbnails: [HEPhotoBrowserSource]? = nil) {
        imageArray = images
        thumbnailArray = thumbnails
    }
    
    func setCurrentIndex(_ index: Int) {
        titleLabel.text = "\(index + 1) / \(imageArray.count)"
        currentIndex = index
        let indexPath = IndexPath.init(row: index, section: 0)
        collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: false)
    }
    
    private func updateSubviews(isShow: Bool) {
        if isShow {
            if imageArray.count > 1 {
                titleLabel.isHidden = false
            }
        } else {
            titleLabel.isHidden = true
        }
    }
}


extension HEPhotoBrowserView: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return imageArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let image = imageArray[indexPath.row]
        let thumbnail = thumbnailArray == nil ? nil : thumbnailArray![indexPath.row]
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CellID, for: indexPath) as! HEPhotoBrowserCell
        cell.delegate = self
        cell.style = self.style
        cell.setImage(image, thumbnail: thumbnail)
        cell.updateSubviews(isShow: presentTransitionCompleted)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        if style.isRTLLayout {
            if presentTransitionCompleted, let cell = cell as? HEPhotoBrowserCell {
                cell.updateSubviews(isShow: true)
            }
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        var index = Int(scrollView.contentOffset.x / self.bounds.size.width)
        if style.isRTLLayout {
            index = imageArray.count - 1 - index
        }
        currentIndex = index
        let count = imageArray.count
        titleLabel.text = "\(index + 1) / \(count)"
    }
}

extension HEPhotoBrowserView: HEPhotoBrowserCellDelegate {
    func photoBrowserCellQuit(_ cell: HEPhotoBrowserCell) {
        self.updateSubviews(isShow: false)
        delegate?.photoBrowserQuit(fromView: cell.imageView)
    }
    
    func photoBrowserCellScrollViewDoingDownDrag(comProprotion: CGFloat) {
        self.updateSubviews(isShow: false)
        delegate?.photoBrowserScrollViewDoingDownDrag(comProprotion: comProprotion)
    }
    
    func photoBrowserCellDidEndDragging(_ cell: HEPhotoBrowserCell) {
        self.updateSubviews(isShow: true)
        delegate?.photoBrowserEndDrag()
    }
    
    func photoBrowserCellLongPressAction(image: UIImage?) {
        delegate?.photoBrowserLongPressAction(image: image)
    }
}

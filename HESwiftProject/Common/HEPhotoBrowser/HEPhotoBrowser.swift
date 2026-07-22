//
//  HEPhotoBrowser.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/2.
//  Copyright © 2020 hemeng. All rights reserved.
//

import Foundation
import Kingfisher

//用协议限制图片源的类型，仅支持UIImage和String类型
protocol HEPhotoBrowserSource { }
extension UIImage: HEPhotoBrowserSource { }
extension String: HEPhotoBrowserSource { }

struct HEPhotoBrowser {
    static let shared: HEPhotoBrowser = HEPhotoBrowser()
    
    var style: HEPhotoBrowserStyle = HEPhotoBrowserStyle()
    
    static func show(
        fromViewController: UIViewController,
        images: [HEPhotoBrowserSource],
        thumbnails: [HEPhotoBrowserSource]?,
        index: Int = 0,
        fromView: UIImageView? = nil,
        getToView: ((_ index: Int) -> UIImageView)? = nil,
        style: HEPhotoBrowserStyle = HEPhotoBrowser.shared.style,
        //deleteBlock: ((_ index: Int) -> Void)? = nil,
        completion:(() -> Void)? = nil)
    {
        let photoBrowserVC = HEPhotoBrowserController.init()
        photoBrowserVC.index = index
        photoBrowserVC.presentedFromView = fromView
        photoBrowserVC.setImages(images, thumbnails: thumbnails)
        photoBrowserVC.getToView = getToView
        photoBrowserVC.style = style
        photoBrowserVC.modalPresentationStyle = .overCurrentContext
        photoBrowserVC.transitioningDelegate = photoBrowserVC
        fromViewController.present(photoBrowserVC, animated: true) {
            completion?()
        }
    }
        
    static func getCacheImage(forKey key: String) -> UIImage? {
        var readImage: UIImage? = nil
        KingfisherManager.shared.cache.retrieveImage(forKey: key, options: [.loadDiskFileSynchronously]) { (result) in
            switch result {
            case .success(let cacheResult):
                switch cacheResult {
                case .memory(let image):
                    readImage = image
                    break
                case .disk(let image):
                    readImage = image
                    break
                default:
                    break
                }
                break
            case .failure(_):
                break
            }
        }
        return readImage
    }
    
    static func log(_ message: String) {
        debugPrint("HEPhotoBrowser LogInfo: \(message)")
    }
}


public struct HEPhotoBrowserStyle {
    
    public init() {}
    
    public var isRTLLayout: Bool = false
    public var isShowLoadingView: Bool = true
    public var loadingProgressColor: UIColor = .white
}

//
//  HEPhotoBrowserController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/11/6.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HEPhotoBrowserController: UIViewController {
    var style: HEPhotoBrowserStyle = HEPhotoBrowser.shared.style
    
    /// 获取用于`dismiss`时的`animator.toView`，值为nil则默认使用`presentedFromView`作为`animator.toView`
    var getToView: ((_ index: Int) -> UIImageView)?
    
    var index: Int = 0
    /// 如果为nil则使用系统默认的present效果
    var presentedFromView: UIImageView?
    /// 如果为nil则使用系统默认的dimiss效果
    private var dismissedFromView: UIImageView?
    private var photoBrowserView: HEPhotoBrowserView!
    private var thumbnailArray: [HEPhotoBrowserSource]?
    private var imageArray = [HEPhotoBrowserSource]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = .black
        photoBrowserView = HEPhotoBrowserView.init(frame: self.view.bounds)
        photoBrowserView.setImages(imageArray, thumbnails: thumbnailArray)
        photoBrowserView.delegate = self
        photoBrowserView.style = style
        if presentedFromView != nil {
            photoBrowserView.presentTransitionCompleted = false
        }
        self.view.addSubview(photoBrowserView)
        photoBrowserView.setCurrentIndex(index)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // RTLLayout布局模式下，系统会在viewWillLayoutSubviews调用前翻转collectiView，要在viewWillLayoutSubviews后scrollToItem
        if style.isRTLLayout {
            photoBrowserView.setCurrentIndex(index)
        }
    }
    
    func setImages(_ images: [HEPhotoBrowserSource], thumbnails: [HEPhotoBrowserSource]? = nil) {
        if thumbnails == nil {
            HEPhotoBrowser.log("no set thumbnails")
        }
        if let thumbnails = thumbnails {
            assert(thumbnails.count != imageArray.count, "HEPhotoBrowser LogInfo: thumbnails.count != imageArray.count")
        }
        imageArray = images
        thumbnailArray = thumbnails
    }
}


extension HEPhotoBrowserController: HEPhotoBrowserDelegate {
    func photoBrowserQuit(fromView: UIImageView) {
        dismissedFromView = fromView
        self.dismiss(animated: true, completion: nil)
    }
    
    func photoBrowserScrollViewDoingDownDrag(comProprotion: CGFloat) {
        self.view.backgroundColor = UIColor.init(white: 0, alpha: 1 - comProprotion)
    }
    
    func photoBrowserEndDrag() {
        
    }
    
    func photoBrowserLongPressAction(image: UIImage?) {
        
    }
}


extension HEPhotoBrowserController: UIViewControllerTransitioningDelegate {
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        guard let presentedFromView = presentedFromView else {
            return nil
        }
        
        let animator = HEPhotoBrowserAnimator.init()
        animator.fromView = presentedFromView
        //做位移动画的iamgeView的toFrame设置 和 最终显示的imageView保持一致，动画效果才能顺滑
        if let thumbnails = thumbnailArray, thumbnails.count > 0 {
            animator.toViewFrame = animator.getToFrameWithImage(thumbnails[index])
        } else if imageArray.count > 0 {
            animator.toViewFrame = animator.getToFrameWithImage(imageArray[index])
        }
        animator.isPresent = true
        animator.completedHandle = {
            self.photoBrowserView.presentTransitionCompleted = true
        }
        return animator
    }
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        guard let dismissedFromView = dismissedFromView, let presentedFromView = presentedFromView else {
            return nil
        }
        
        let dismissToView = self.getToView?(photoBrowserView.currentIndex)
        let animator = HEPhotoBrowserAnimator.init()
        animator.fromView = dismissedFromView
        animator.toView = dismissToView ?? presentedFromView
        animator.isPresent = false
        return animator
    }
}

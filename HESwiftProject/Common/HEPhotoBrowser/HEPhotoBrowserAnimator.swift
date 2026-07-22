//
//  HEPhotoBrowserAnimator.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/2.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HEPhotoBrowserAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    enum MoveViewSource {
        ///fromView保留在原位置，moveView根据fromView的内容创建一个新的view用于转场动画，动画结束后移除，该模式适用于普通图片放大转场效果，fromView必须传一个UIImageView
        case new
        ///fromView用作moveView，转场开始时fromView从原来父视图上移除，转场结束后添加到toViewController的目标位置上，该模式适用于列表上播放的视频点击放大的场景
        case old
    }
    
    ///default：.new
    var moveViewSource: MoveViewSource = .new
    var isPresent: Bool = true
    ///if moveViewSource == .new,fromView必须传UIImageView
    var fromView: UIView!
    var toView: UIView?
    var toViewFrame: CGRect?
    var completedHandle: (() -> Void)?
    private var moveView: UIView!
    
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return isPresent ? 0.35 : 0.25
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        //获取将要显示的viewController
        guard let fromViewController = transitionContext.viewController(forKey: UITransitionContextViewControllerKey.from), let toViewController = transitionContext.viewController(forKey: UITransitionContextViewControllerKey.to) else {
            return
        }
        //获取容器view
        let containerView = transitionContext.containerView
        if isPresent {
            //将toVC.view的frame设置为toVC最终显示出来的frame
            toViewController.view.frame = transitionContext.finalFrame(for: toViewController)
            toViewController.view.alpha = 0
            containerView.addSubview(toViewController.view)
        } else {
            fromViewController.view.alpha = 1.0
            containerView.addSubview(fromViewController.view)
        }
        
        
        //获取起始frame和终点frame (相对于containerView的frame)
        let fromFrame = fromView.superview?.convert(fromView.frame, to: containerView) ?? .zero
        var toFrame = CGRect.zero
        if let view = toView {
            toFrame = view.superview?.convert(view.frame, to: containerView) ?? .zero
        } else if let frame = toViewFrame {
            toFrame = frame
        }
        
        if moveViewSource == .new {
            let imageView = UIImageView.init()
            imageView.backgroundColor = .clear
            imageView.contentMode = .scaleAspectFill
            if let image = (fromView as? UIImageView)?.image {
                imageView.image = image
            }
            imageView.clipsToBounds = true
            moveView = imageView
        } else {
            if let _ = fromView.superview {
                fromView.removeFromSuperview()
            }
            moveView = fromView
        }
        moveView.frame = fromFrame
        containerView.addSubview(moveView)
        if moveViewSource == .new, !isPresent {//退出时隐藏浏览器内部的图片，之所以放在这里隐藏，为了保证做动画的imageView添加了之后再移除，这样效果顺滑，否则可能会闪一下
            fromView.isHidden = true
        }
        
        let duration = self.transitionDuration(using: transitionContext)
        UIView.animate(withDuration: duration, delay: 0, options: UIView.AnimationOptions.curveEaseOut) {
            self.moveView.frame = toFrame
            if self.isPresent {
                toViewController.view.alpha = 1.0
            } else {
                fromViewController.view.alpha = 0
            }
            
        } completion: { (isFinished) in
            //动画结束后移除moveView
            self.moveView.removeFromSuperview()
            self.completedHandle?()
            //告诉系统转场动画已完成
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
    
    
    func getToFrameWithImage(_ image: HEPhotoBrowserSource) -> CGRect {
        if image is String {
            if let image = HEPhotoBrowser.getCacheImage(forKey: (image as! String)) {
                return HEPhotoBrowserCell.getImageContentFrame(imageSize: image.size)
            }
        } else if image is UIImage {
            return HEPhotoBrowserCell.getImageContentFrame(imageSize: (image as! UIImage).size)
        }
        
        return HEPhotoBrowserCell.defaultImageFrame
    }
}

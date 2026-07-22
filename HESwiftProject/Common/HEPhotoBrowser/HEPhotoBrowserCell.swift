//
//  HEPhotoBrowserCell.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/11/6.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit
import Kingfisher

protocol HEPhotoBrowserCellDelegate: NSObjectProtocol {
    func photoBrowserCellQuit(_ cell: HEPhotoBrowserCell)
    func photoBrowserCellScrollViewDoingDownDrag(comProprotion: CGFloat)
    func photoBrowserCellDidEndDragging(_ cell: HEPhotoBrowserCell)
    func photoBrowserCellLongPressAction(image: UIImage?)
}

class HEPhotoBrowserCell: UICollectionViewCell, UIScrollViewDelegate, UIGestureRecognizerDelegate {
    enum State {
        /// 展示默认占位图
        case nothing
        /// 展示缩略图
        case thumbnailReady
        /// 展示大图
        case allReady
    }
    
    private var state: State = .nothing
    var style: HEPhotoBrowserStyle = HEPhotoBrowser.shared.style
    weak var delegate: HEPhotoBrowserCellDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.backgroundColor = .clear
        self.contentView.backgroundColor = .clear
        
        self.contentView.addSubview(containerView)
        containerView.addSubview(backgroundImageView)
        containerView.addSubview(effectView)
        containerView.addSubview(scrollView)
        scrollView.addSubview(imageView)
        
        addGestures()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lazy UI
    private lazy var containerView: UIView = {
        let containerView = UIView(frame: CGRect(x: 10, y: 0, width: self.contentView.bounds.width - 20, height: self.contentView.bounds.height))
        return containerView
    }()
    
    private lazy var backgroundImageView: UIImageView = {
        let backgroundImageView = UIImageView.init(frame: self.containerView.bounds)
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.layer.masksToBounds = true
        return backgroundImageView
    }()
    
    private lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect.init(style: .dark)
        let effectView = UIVisualEffectView.init(effect: effect)
        effectView.frame = self.containerView.bounds;
        effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        return effectView
    }()
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView.init(frame: self.containerView.bounds)
        scrollView.backgroundColor = .clear
        scrollView.alpha = 1
        //先不允许缩放，设置了最终要显示的frame后才允许；即 连缩率图都还没加载出来只显示本地的占位图资源时不允许缩放操作
        scrollView.maximumZoomScale = 1.0
        scrollView.minimumZoomScale = 1.0
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentSize = .zero
        scrollView.delegate = self
        return scrollView
    }()
    
    private(set) lazy var imageView: UIImageView = {
        let imageView = UIImageView.init(frame: scrollView.bounds)
        imageView.center = CGPoint.init(x: scrollView.frame.size.width / 2, y: scrollView.frame.size.height / 2)
        imageView.contentMode = .scaleAspectFit
        imageView.layer.masksToBounds = true
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    private lazy var loadingProgressView: HEPhotoBrowserProgressView = {
        let progressView = HEPhotoBrowserProgressView.init(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        self.contentView.addSubview(progressView)
        progressView.center = self.contentView.center
        return progressView
    }()
    
    
    //MARK: - Update Subviews
    func setImage(_ image: HEPhotoBrowserSource, thumbnail: HEPhotoBrowserSource?) {
        recover()//防止cell复用显示异常，重置相关参数
        
        if image is UIImage {
            setImage(image as! UIImage)
        } else if image is String {
            setImageUrl(image as! String, thumbnailUrl: thumbnail as? String)
        }
    }
    
    /// 必须在`setImage(_ image: HEPhotoBrowserSource, thumbnail: HEPhotoBrowserSource?)`之后调用
    func updateSubviews(isShow: Bool) {
        if isShow {
            imageView.isHidden = false
            if style.isShowLoadingView, state != .allReady {//需要展示loading且大图还在加载中
                loadingProgressView.isHidden = false
            }
        } else {
            imageView.isHidden = true
            loadingProgressView.isHidden = true
        }
    }
    
    private func recover() {
        isSetFinalImageFrame = false
        state = .nothing
        scrollView.zoomScale = scrollView.minimumZoomScale
    }
    
    private func setImage(_ image: UIImage) {
        self.state = .allReady
        imageView.image = image
        updateImageFrame(imageSize: image.size)
        backgroundImageView.image = image
    }
    
    ///缩率图的size宽高比需要和大图保持一致
    private func setImageUrl(_ imageUrl: String, thumbnailUrl: String?) {
        var placeholder: UIImage? = nil
        if let thumbnail = thumbnailUrl, let image = HEPhotoBrowser.getCacheImage(forKey: thumbnail) {
            self.state = .thumbnailReady
            placeholder = image
            //缩略图的宽高比和大图一致，所以有了缩率图就可以设置好frame
            updateImageFrame(imageSize: image.size)
        } else if let image = UIImage.init(named: "img_moment_default") {
            self.state = .nothing
            placeholder = image
            imageView.frame = HEPhotoBrowserCell.defaultImageFrame
        }
                
        var isNeedYYWebImage = false
        if #available(iOS 14.0, *) {//iOS14系统支持了webp格式
        } else {
            if imageUrl.hasSuffix(".webp") {
                isNeedYYWebImage = true
            }
        }
        
        if isNeedYYWebImage {
            imageView.setImageWith(URL.init(string: imageUrl), placeholder: placeholder, options: [.setImageWithFadeAnimation]) { [weak self] (image, url, type, stage, error) in
                guard let weakSelf = self else { return }
                if let image = image, error == nil {//加载成功
                    weakSelf.state = .allReady
                    //图片加载完成后更新图片的frame
                    weakSelf.updateImageFrame(imageSize: image.size)
                    //移除loadingView
                    if weakSelf.style.isShowLoadingView {
                        weakSelf.loadingProgressView.isHidden = true
                    }
                }
            }
            
            //模糊背景加载缩略图就够了，优先用缩略图没有才用大图
            let backgroundImageUrl = thumbnailUrl != nil ? thumbnailUrl! : imageUrl
            backgroundImageView.setImageWith(URL.init(string: backgroundImageUrl))
            
        } else {
            var options: KingfisherOptionsInfo = []
//            if cacheType == .memoryOnly {
//                options.append(.cacheMemoryOnly)
//            }
            imageView.kf.setImage(with: URL.init(string: imageUrl), placeholder: placeholder, options: options, progressBlock: { [weak self] receivedSize, totalSize in
                guard let weakSelf = self else { return }
                if !weakSelf.loadingProgressView.isHidden {
                    weakSelf.loadingProgressView.setProgress(Double(receivedSize) / Double(totalSize))
                }
            }) { [weak self] (result) in
                guard let weakSelf = self else { return }
                switch result {
                case .success(let value/*RetrieveImageResult*/):
                    weakSelf.state = .allReady
                    //图片加载完成后更新图片的frame
                    weakSelf.updateImageFrame(imageSize: value.image.size)
                    //移除loadingView
                    if weakSelf.style.isShowLoadingView {
                        weakSelf.loadingProgressView.isHidden = true
                    }
                    
                    break
                case .failure(_):
                    
                    break
                }
            }
            
            //模糊背景加载缩略图就够了，优先用缩略图没有才用大图
            let backgroundImageUrl = thumbnailUrl != nil ? thumbnailUrl! : imageUrl
            backgroundImageView.kf.setImage(with: URL.init(string: backgroundImageUrl), options: options)
        }
    }
    
    ///是否设置了最终展示的frame
    private var isSetFinalImageFrame = false
    private func updateImageFrame(imageSize: CGSize) {
        if isSetFinalImageFrame { return }
        
        //根据image宽高 计算imageview展示的宽高 和 最大的放大倍数
        self.imageView.frame = HEPhotoBrowserCell.getImageContentFrame(imageSize: imageSize)
        
        if imageSize.width / imageSize.height > scrollView.bounds.width / scrollView.bounds.height {//图片宽高比大于屏幕宽高比
            self.scrollView.maximumZoomScale = max(2.5, scrollView.bounds.height / self.imageView.frame.height)
        }
        self.scrollView.contentSize = self.imageView.frame.size
        
        isSetFinalImageFrame = true
    }
    
    ///占位图的frame
    static let defaultImageFrame = CGRect.init(x: 0, y: (UIScreen.main.bounds.height - UIScreen.main.bounds.width) / 2, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.width)
    ///根据图片的尺寸计算出imageView最终展示所需的frame
    class func getImageContentFrame(imageSize: CGSize) -> CGRect {
        let imageViewSize = CGSize.init(width: UIScreen.main.bounds.width, height: imageSize.height / imageSize.width * UIScreen.main.bounds.width)
        var originY: CGFloat
        if imageSize.width / imageSize.height > UIScreen.main.bounds.width / UIScreen.main.bounds.height {//图片宽高比大于屏幕宽高比
            originY = (UIScreen.main.bounds.height - imageViewSize.height) / 2//竖直居中
        } else {//图片宽高比小于屏幕宽高比，图片比屏幕高要长
            originY = 0 //图片顶部和屏幕顶部对齐
        }
        return CGRect.init(x: 0, y: originY, width: imageViewSize.width, height: imageViewSize.height)
    }
    
    
    //MARK: - UIScrollViewDelegate
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        //缩放过程中图片始终处于屏幕的中心
        let offsetX = (scrollView.frame.size.width > scrollView.contentSize.width) ? (scrollView.frame.size.width - scrollView.contentSize.width) * 0.5 : 0.0
        let offsetY = (scrollView.frame.size.height > scrollView.contentSize.height) ? (scrollView.frame.size.height - scrollView.contentSize.height) * 0.5 : 0.0
        imageView.center = CGPoint.init(x: scrollView.contentSize.width * 0.5 + offsetX, y: scrollView.contentSize.height * 0.5 + offsetY)
    }
    
    
    //MARK: - Tap Gesture
    private func addGestures() {
        //单击退出手势
        let dismissTap = UITapGestureRecognizer.init(target: self, action: #selector(singleTapAction(_:)))
        self.addGestureRecognizer(dismissTap)
        
        //双击缩放手势
        let zoomTap = UITapGestureRecognizer.init(target: self, action: #selector(doubleTapAction(_:)))
        zoomTap.numberOfTapsRequired = 2
        dismissTap.require(toFail: zoomTap)
        self.addGestureRecognizer(zoomTap)
        
        //长按手势
        let longPressGes = UILongPressGestureRecognizer.init(target: self, action: #selector(longPressAction(_:)))
        self.addGestureRecognizer(longPressGes)
        
        // 必须加在图片容器上，否则长图下拉不能触发
        let panGesture = UIPanGestureRecognizer.init(target: self, action: #selector(doPan(_:)))
        panGesture.delegate = self
        scrollView.addGestureRecognizer(panGesture)
    }
    
    @objc private func singleTapAction(_ sender: UITapGestureRecognizer) -> Void {
        delegate?.photoBrowserCellQuit(self)
    }
    
    @objc private func doubleTapAction(_ sender: UITapGestureRecognizer) -> Void {
        let newZoomScale = scrollView.zoomScale > 1.0 ? 1.0 : self.scrollView.maximumZoomScale
        UIView.animate(withDuration: 0.3, animations: {
            self.scrollView.zoomScale = newZoomScale
        })
    }
    
    @objc private func longPressAction(_ sender: UIGestureRecognizer) -> Void {
        delegate?.photoBrowserCellLongPressAction(image: imageView.image)
    }
    
    
    //MARK: - Pan Gesture
    /*
     scrollView上缩放imageView，imageView在scrollView中间，缩放滑动期间相关位置参数变化规则如下
     初始：scrollView.frame = (0,0,375,667)，imageView.frame = (0,183.5,375,300),scrollView.contentOffset = (0,0)
     放大2倍center固定在中间：imageView.frame = (0,33.5,750,600)，scrollview.contentOffset = (187.5,0)
     放大3倍，imageView(frame:0,0,1125,900)，scrollview.contentOffset = (375,116.5)
     
     imageView.height <= scrollView.height时，一下拉scrollView.contentOffset.y就为负值
     */
    
    ///是否正在拖拽
    private var isDoingPan = false
    ///拖拽是不是正在向下，如果是，退回页面，否则，弹回
    private var directionIsDown = false
    ///向下拖拽手势开始时的X，在拖拽开始时赋值，拖拽结束且没有退回页面时置0
    private var panBeginX: CGFloat = 0.0
    ///向下拖拽手势开始时的Y，在拖拽开始时赋值，拖拽结束且没有退回页面时置0
    private var panBeginY: CGFloat = 0.0
    ///最多移动多少时，页面完全透明，图片达到最小状态
    private var maxMoveOffsetY: CGFloat = UIScreen.main.bounds.height * 0.8
    ///当移动达到MAX_MOVE_OF_Y时，图片缩小的比例
    private var minZoomScale: CGFloat = 0.3
    ///拖拽进度，值为0--1之间，为1时背景全透明、moveImage的size最小
    private var comProprotion: CGFloat = 0 {
        willSet {
            delegate?.photoBrowserCellScrollViewDoingDownDrag(comProprotion: newValue)
        }
    }
    ///记录上一次手指在竖直方向的位置，用于和新的手指移动点比较，判断拖拽方向
    private lazy var panLastY: CGFloat = 0.0
    ///记录开始拖拽时图片的位置和大小
    private var imageOriginYBeforeDrag: CGFloat = 0.0
    private var sizeBeforeDrag = CGSize.zero
    private var centerBeforeDrag = CGPoint.zero
    ///记录开始拖拽时scrollView的offsetX
    private var scrollOffsetXBeforeDrag: CGFloat = 0.0
    ///向下拖拽手势开始时手指的点转化到imageViewframe坐标系上，x方向point到center的距离比例
    private var xScaleInImageView: CGFloat = 0
    ///向下拖拽手势开始时手指的点转化到imageViewframe坐标系上，y方向的距离比例
    private var yScaleInImageView: CGFloat = 0
    
    @objc private func doPan(_ sender: UIPanGestureRecognizer) {
        if sender.state == .changed {//触发几率最大的条件分支放在最前面效率最高
            panChanged(sender)
            return
        }
        
        if sender.state == .began {
            panBegan(sender)
            return
        }
        
        //拖动结束
        panEnd(sender)
    }
    
    private func panBegan(_ sender: UIPanGestureRecognizer) {
        panBeginX = sender.location(in: self).x//赋值初始x
        panBeginY = sender.location(in: self).y//赋值初始Y
        isDoingPan = true
        centerBeforeDrag = imageView.center
        sizeBeforeDrag = imageView.frame.size
        imageOriginYBeforeDrag = imageView.frame.origin.y
        //移动中重置imageView的centerX需要考虑到scrollView初始的offset
        scrollOffsetXBeforeDrag = scrollView.contentOffset.x
        
        //.location(in: imageView)是按照view原始的frame转化的，举个栗子：正常没缩放时手指点到图片上location（in:）得到的point=（50，100），放大后frame的size扩大了2倍，还点到之前的那个像素点上location转化的point还是（50，100）；所以需要乘以zoomScale，映射成缩放倍数后在imageView上对应的point
        let pointX = sender.location(in: imageView).x * scrollView.zoomScale
        xScaleInImageView = (pointX - imageView.frame.size.width/2) / imageView.frame.size.width
        let pointY = sender.location(in: imageView).y * scrollView.zoomScale
        yScaleInImageView = pointY / imageView.frame.size.height
    }
    
    private func panChanged(_ sender: UIPanGestureRecognizer) {
        let panCurrentX = sender.location(in: self).x//触摸点当前的x
        let panCurrentY = sender.location(in: self).y;//触摸点当前的y
        
        //判断是不是正在向下拖拽
        directionIsDown = panCurrentY > panLastY
        panLastY = panCurrentY
        
        //拖拽进度
        comProprotion = (panCurrentY - panBeginY) / maxMoveOffsetY
        comProprotion = min(comProprotion, 1.0)//willSet方法中通知代理
        
        if panCurrentY > panBeginY {//当前的y比起始的时候大
            let sizeScale = 1 - comProprotion * (1 - minZoomScale)
            imageView.frame.size = CGSize.init(width: sizeBeforeDrag.width * sizeScale, height: sizeBeforeDrag.height * sizeScale)
        } else {//当前的Y比起始的时候还小，此时图片的大小保持原状
            imageView.frame.size = sizeBeforeDrag
        }
        //+ (panCurrentY - panBeginY) 是让imageView的top和手指相对距离保持固定
        //+ (sizeBeforeDrag.height - imageView.frame.size.height) * yScaleInImageView 是在前面基础上进一步修正，让手指映射在imageView的point始终和手指重合，视觉上的效果看起来是imageView围绕手指的这个点在移动和缩放
        //+ scrollView.contentOffset.y是为了抵消滑动时scrollView偏移量的影响
        imageView.frame.origin.y = imageOriginYBeforeDrag + (panCurrentY - panBeginY) + (sizeBeforeDrag.height - imageView.frame.size.height) * yScaleInImageView + scrollView.contentOffset.y
        //水平方向的计算原理同上，- scrollOffsetXBeforeDrag是因为滑动开始时可能scrollOffsetXBeforeDrag > 0
        imageView.center.x = centerBeforeDrag.x + (panCurrentX - panBeginX) + (sizeBeforeDrag.width - imageView.frame.size.width) * xScaleInImageView + scrollView.contentOffset.x - scrollOffsetXBeforeDrag
        
        //更新背景透明度
        backgroundImageView.alpha = 1 - comProprotion
        effectView.alpha = 1 - comProprotion
    }
    
    private func panEnd(_ sender: UIPanGestureRecognizer) {
        guard isDoingPan else { return }
        
        if directionIsDown {//退出界面
            delegate?.photoBrowserCellQuit(self)
        } else {//恢复拖拽前的位置和大小
            UIView.animate(withDuration: 0.15, animations: {
                self.imageView.frame.size = self.sizeBeforeDrag
                self.imageView.center = self.centerBeforeDrag
                self.comProprotion = 0
                
                self.backgroundImageView.alpha = 1
                self.effectView.alpha = 1
            }) { (isFinished) in
                self.isDoingPan = false
                self.delegate?.photoBrowserCellDidEndDragging(self)
            }
        }
    }
    
    
    //MARK: - UIGestureRecognizerDelegate
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // 只处理pan手势
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer else {
            return true
        }
        // 向上滑动时，不响应手势
        let velocity = pan.velocity(in: self)
        if velocity.y < 0 {
            return false
        }
        // 横向滑动时，不响应pan手势
        if abs(Int(velocity.x)) > Int(velocity.y) {
            return false
        }
        // 向下滑动，如果图片顶部超出可视区域，不响应手势
        if scrollView.contentOffset.y > 0 {
            return false
        }
        // 响应允许范围内的下滑手势
        return true
    }

    //拖拽期间禁用其他手势
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return !isDoingPan
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive press: UIPress) -> Bool {
        return !isDoingPan
    }
}

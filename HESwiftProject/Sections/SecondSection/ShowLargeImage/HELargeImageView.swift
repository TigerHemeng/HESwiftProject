//
//  HELargeImageView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/1/28.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

class HELargeImageScrollView: UIScrollView, UIScrollViewDelegate {
    var imageView: HELargeImageView!
    let image: UIImage
    
    init(frame: CGRect, image: UIImage) {
        self.image = image
        super.init(frame: frame)
        // Set up the UIScrollView
        self.showsVerticalScrollIndicator = false
        self.showsHorizontalScrollIndicator = false
        self.bouncesZoom = true
        self.decelerationRate = .fast
        self.delegate = self
        self.backgroundColor = .white
        
        let imageRect = getImageRect()
        let imageScale = imageRect.size.width / image.size.width
        //根据图片的缩放计算scrollview的缩放次数
        // 图片相对于视图放大了1/imageScale倍，所以用log2(1/imageScale)得出缩放次数，
        // 然后通过pow得出缩放倍数，至于为什么要加1，
        // 是希望图片在放大到原图比例时，还可以继续放大一次（即2倍），可以看的更清晰
        let lev = ceil(log2(1/imageScale)) + 1
        self.minimumZoomScale = 1
        self.maximumZoomScale = pow(2, lev)//2的lev次方
        debugPrint("maximumZoomScale = \(maximumZoomScale)")
        imageView = HELargeImageView.init(frame: imageRect, image: image, scale: imageScale)
        self.addSubview(imageView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func getImageRect() -> CGRect {
        let frame = self.bounds //显示区域
        var imageRect = CGRect.init(x: 0, y: 0, width: frame.size.width, height: frame.size.width * (image.size.height / image.size.width))
        if image.size.width / image.size.height >= frame.size.width / frame.size.height {//大图比展示区域更宽
            imageRect.origin.y = (frame.size.height - imageRect.size.height) / 2
        } else {
            
        }
        self.contentSize = imageRect.size
        return imageRect
    }
    
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        //缩放过程中图片始终处于屏幕的中心
        let offsetX = (scrollView.frame.size.width > scrollView.contentSize.width) ? (scrollView.frame.size.width - scrollView.contentSize.width) * 0.5 : 0.0
        let offsetY = (scrollView.frame.size.height > scrollView.contentSize.height) ? (scrollView.frame.size.height - scrollView.contentSize.height) * 0.5 : 0.0
        imageView.center = CGPoint.init(x: scrollView.contentSize.width * 0.5 + offsetX, y: scrollView.contentSize.height * 0.5 + offsetY)
    }
}



/*
 CATiledLayer 仅适用于超大图，如果图片本身尺寸不是非常大，用CATiledLayer可能会比contentsOfFile占用更大内存
 如果CATiledLayer不设置LODB，即放大不触发draw则放大后很模糊，内存占用当然是比contentsOfFile小，但是放大后很模糊；可以把LODB设置一个较低的值，比如LODB设置2，zoomScale为16时清晰度也还可以，LODB越大占用的内存越大，可以调节LODB平衡清晰度和内存
 */
//重新指定了Layer为CATiledLayer，然后在tileLayer执行分块绘制时（调用drawrect），根据给定的区域（rect）对应到超大图的区域进行绘制
//参考：https://www.cnblogs.com/v-jing/p/8005224.html
class HELargeImageView: UIView {
    let imageScale: CGFloat!
    let image: UIImage!
    
    override class var layerClass: AnyClass {
        return CATiledLayer.self
    }
    
    init(frame: CGRect, image: UIImage, scale: CGFloat) {
        imageScale = scale
        self.image = image
        super.init(frame: frame)
        let tiledLayer = self.layer as! CATiledLayer
        //根据图片的缩放计算scrollview的缩放次数
        // 图片相对于视图放大了1/imageScale倍，所以用log2(1/imageScale)得出缩放次数，
        // 然后通过pow得出缩放倍数，至于为什么要加1，
        // 是希望图片在放大到原图比例时，还可以继续放大一次（即2倍），可以看的更清晰
        let lev = Int(ceil(log2(1/scale))) + 1
        debugPrint("lev = \(lev)")
        /*
         例子：仅设置LOD，不设置LODB
         LOD设置为3：scrollView的zoomScale为 1, 1/2, 1/4时重绘
         LOD设置为5：scrollView的zoomScale为 1, 1/2，1/4，1/8, 1/16时重绘
         
         同时设置LOD和LODB
         1、LOD >= LODB
         levelsOfDetail表示一共有多少个drawLayer的位置
         levelsOfDetailBias表示比1大的位置里有多少个drawLayer的位置（包括1）
         LOD = 3，LODB = 3，zoomScale为 1、2、4 时重绘
         
         2、LOD < LODB,则每相差2倍就会drawLayer一下
         */
        
        //levelsOfDetail:从UIScrollView的1倍zoomScale开始，能够支持细节刷新的缩小级数。每一级是上一级的1/2，所以假设levelsOfDetail = n，levelsOfDetailBias不指定的话，CATiledLayer将会在UIScrollView的zoomScale为以下数字时重新drawLayer,也就是 1/2, 1/4, 1/8, 1/16, ... , 1/2^n
        //缩小级别重绘设置，每一个层级的分辨率是上一层级的½
        tiledLayer.levelsOfDetail = 1//默认值是1
        //levelsOfDetailBias: layer的放大级别重绘设置，每一个层级分辨率是后面层级的2倍,使用默认值(不设置)，放大后不会重绘
        tiledLayer.levelsOfDetailBias = lev//默认值是0
        //tiledLayer.tileSize = CGSize.init(width: 50, height: 50)
        
//        if(self.tileCount>0){
//            CATiledLayer *tileLayer = (CATiledLayer *)self.layer;
//            CGSize tileSize = self.bounds.size;
//            NSInteger tileSizeScale = sqrt(self.tileCount)/2;
//            tileSize.width /=tileSizeScale;
//            tileSize.height/=tileSizeScale;
//            tileLayer.tileSize = tileSize;
//        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        //将视图frame映射到实际图片的frame
        let tileRect = CGRect.init(x: rect.origin.x / imageScale, y: rect.origin.y / imageScale, width: rect.size.width / imageScale, height: rect.size.height / imageScale)
        //截取指定图片区域，重绘
        let tileImage = HESystemUtils.getPartImage(withOrigin: image, rect: tileRect)
//        if let context = UIGraphicsGetCurrentContext() {
//            UIGraphicsPushContext(context)
//        }
        tileImage.draw(in: rect)
//        UIGraphicsPopContext()
    }
    
    
}

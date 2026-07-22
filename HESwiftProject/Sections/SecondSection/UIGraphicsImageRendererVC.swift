//
//  UIGraphicsImageRendererVC.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/1/29.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

//具体绘制：https://blog.csdn.net/qq_30185503/article/details/105585740
class UIGraphicsImageRendererVC: HEViewController {
    //图像渲染器保留核心图形上下文的缓存，因此重用相同的渲染器比创建新的渲染器更有效
    private var renderer: UIGraphicsImageRenderer?
    private lazy var renderSize = CGSize.init(width: self.view.bounds.size.width, height: self.view.bounds.size.width)
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(imageView)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if renderer == nil {
            renderer = UIGraphicsImageRenderer.init(size: renderSize)
        }
        
        imageView.frame = self.view.bounds
        //imageView.image = drawColorImage()
        //imageView.image = drawStrokeColorImage()
        //imageView.image = drawBlendColorImage()
        imageView.image = drawRoundColorImage()
    }
    
    func drawColorImage() -> UIImage? {
        guard let renderer = renderer else { return nil }
        return renderer.image { (context) in
            UIColor.green.setFill()
            let rect = CGRect.init(x: 10, y: 0, width: 200, height: self.renderSize.height)
            let path = UIBezierPath.init(roundedRect: rect, byRoundingCorners: .allCorners, cornerRadii: CGSize.init(width: 20, height: 20))
            path.addClip()
            UIRectFill(rect)
        }
    }
    
    func drawStrokeColorImage() -> UIImage? {
        guard let renderer = renderer else { return nil }
        return renderer.image { (context) in
            //通过闭包中的UIGraphicsRendererContext超类来访问一些高级绘图功能，例如fill(_:)方法。
            UIColor.darkGray.setStroke()
            context.stroke(renderer.format.bounds)
            UIColor.systemPink.setFill()
            context.fill(CGRect(x: 10, y: 10, width: 140, height: 140))
        }
    }
    
    func drawBlendColorImage() -> UIImage? {
        guard let renderer = renderer else { return nil }
        return renderer.image { (context) in
            //指定绘图操作的混合模式
            UIColor.darkGray.setStroke()
            context.stroke(renderer.format.bounds)
            UIColor.cyan.setFill()
            context.fill(CGRect(x: 10, y: 10, width: 140, height: 140))
            UIColor.orange.setFill()
            context.fill(CGRect(x: 60, y: 60, width: 140, height: 140), blendMode: .multiply)//使用乘法的混合模式绘制了第二个正方形
        }
    }
    
    func drawRoundColorImage() -> UIImage? {
        guard let renderer = renderer else { return nil }
        return renderer.image { (context) in
            UIColor.darkGray.setStroke()
            context.stroke(renderer.format.bounds)
            UIColor.cyan.setFill()
            context.fill(CGRect(x: 10, y: 10, width: 140, height: 140))
            UIColor.systemPink.setFill()
            context.fill(CGRect(x: 60, y: 60, width: 140, height: 140), blendMode: .multiply)
            
            //闭包中有的UIGraphicsImageRendererContext具有cgContext变量属性，允许您★★直接使用核心图形渲染功能
            UIColor.orange.setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 60, y: 60, width: 140, height: 140))
        }
    }
}

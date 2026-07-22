//
//  HEShowLargeImageVC.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/1/28.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

class HEShowLargeImageVC: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        //"zhongguo2.jpg"直接用 contentsOfFile/iamgeNamed 加载解压出来有200多MB
        
        //大图加载方案：
        //方式1：UIGraphicsImageRenderer，渲染大图时间略久，但是竟然几乎没消耗内存，只是渲染时偶然升高一些
//        let start = CFAbsoluteTimeGetCurrent()
//        let imageView = UIImageView.init(frame: self.view.bounds)
//        imageView.image = HEUtils.drawImageUsingUIGraphicsImageRenderer(name: "zhongguo2.jpg", size: imageView.frame.size)
//        self.view.addSubview(imageView)
//        debugPrint("duration = \(CFAbsoluteTimeGetCurrent() - start)")
//        return
        
        
        //方式2：CATiledLayer分块加载
        if let imagePath = Bundle.main.path(forResource: "zhongguo2.jpg", ofType: nil),
           let image = UIImage.init(contentsOfFile: imagePath) {
            let imageContainerView = HELargeImageScrollView.init(frame: CGRect.init(x: 0, y: 0, width: self.view.bounds.size.width, height: self.view.bounds.size.height - kNavBarHeight), image: image)
            self.view.addSubview(imageContainerView)
        }
    }
}




//
//  HEFilterViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/7/30.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

class HEFilterViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = .cyan
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        self.view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let filter = CIFilter.init(name: "CIGaussianBlur")
        filter?.setDefaults()
        // filterImage.JPG
        if let originalImage = UIImage.init(named: "filterImage.JPG") {
            filter?.setValue(CIImage.init(image: originalImage), forKey: kCIInputImageKey)
            //设置模糊半径值（越大越模糊），默认大概是value=10左右的效果
            //filter?.setValue(3, forKey: kCIInputRadiusKey)

            if let outputImage = filter?.outputImage {
                let rect = CGRect (origin:  CGPoint .zero, size: originalImage.size)
                //imageView.image = UIImage.init(ciImage: outputImage)
                let context = CIContext.init()
                let cgImage = context.createCGImage(outputImage, from: rect)
                imageView.image = UIImage.init(cgImage: cgImage!)
            }
        }
    }

}

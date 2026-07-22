//
//  HENavigationBar.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/8.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

//class HENavigationBar: UINavigationBar {
//
//    // 自定义UINavigationBar高度
//    override var intrinsicContentSize: CGSize {
//        return CGSize(width: UIView.noIntrinsicMetric, height: 100)
//    }
//}

class HENavigationBar: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        let bar = UINavigationBar()
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private lazy var backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    private lazy var shadowView: UIView = {
        let view = UIView()
        view.backgroundColor = shadowColor
        return view
    }()
    
    var shadowColor: UIColor = .clear {
        didSet {
            shadowView.backgroundColor = oldValue
        }
    }
}

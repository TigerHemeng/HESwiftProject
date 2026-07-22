//
//  UIView+Placeholder.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/12/23.
//  Copyright © 2023 hemeng. All rights reserved.
//

import Foundation

extension UIView: HECompatible {
    // Static stored properties not supported in generic types
    fileprivate struct PlaceholderKey {
        static var placeholderView = "PlaceholderViewKey"
        static var originalScrollEnabled = "OriginalScrollEnabledKey"
        static var placeholderTarget = "PlaceholderTargetKey"
        static var placeholderSelector = "PlaceholderSelectorKey"
    }
}

extension HEWrapper where Base: UIView {
    
    enum PlaceholderType {
        /// 无网络、网络错误
        case noNetwork
        case noData
        case loading
        case noLogin
        /// 自定义占位view，撑满PlaceholderView
        case custom(customView: UIView)
    }
    
    enum DisplayStyle {
        /// 浅色背景，default
        case light
        /// 深色背景
        case dark
    }
    
    private var placeholderView: UIView? {
        get {
            return objc_getAssociatedObject(base, &UIView.PlaceholderKey.placeholderView) as? UIView
        }
        set {
            objc_setAssociatedObject(base, &UIView.PlaceholderKey.placeholderView, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    fileprivate var originalScrollEnabled: Bool? {
        get {
            objc_getAssociatedObject(base, &UIView.PlaceholderKey.originalScrollEnabled) as? Bool
        }
        set {
            objc_setAssociatedObject(base, &UIView.PlaceholderKey.originalScrollEnabled, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN)
        }
    }
    
    fileprivate var placeholderTarget: Any? {
        get {
            objc_getAssociatedObject(base, &UIView.PlaceholderKey.placeholderTarget)
        }
        set {
            objc_setAssociatedObject(base, &UIView.PlaceholderKey.placeholderTarget, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN)
        }
    }
    
    fileprivate var placeholderSelector: Selector? {
        get {
            objc_getAssociatedObject(base, &UIView.PlaceholderKey.placeholderSelector) as? Selector
        }
        set {
            objc_setAssociatedObject(base, &UIView.PlaceholderKey.placeholderSelector, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_COPY_NONATOMIC)
        }
    }
    
    /// 显示占位view
    /// - Parameters:
    ///  - type: 占位view的类型，支持几种通用样式和.custom自定义样式
    ///  - frame: 为nil时默认使用superView的bounds
    ///  - imageName: 本地的图片名称，为nil使用默认的
    ///  - text: 占位view描述文案，为nil使用默认的
    ///  - target: 点击占位view需要响应方法则设置该参数
    ///  - selector: 点击占位view需要响应方法则设置该参数
    ///  - style: 样式风格，drak/light
    /// - Returns: UIView，可获取placeholderView进行其他处理
    @discardableResult
    func showPlaceholderView(type: PlaceholderType, frame: CGRect? = nil, imageName: String? = nil, text: String? = nil, target: Any? = nil, selector: Selector? = nil, style: DisplayStyle = .light) -> UIView {
        var mutatingSelf = self
        // 如果是UIScrollView及其子类，占位图展示期间禁止scroll
        if base.isKind(of: UIScrollView.self) {
            // 先记录原本的isScrollEnabled
            mutatingSelf.originalScrollEnabled = (base as! UIScrollView).isScrollEnabled
            // 再将isScrollEnabled设为false
            (base as! UIScrollView).isScrollEnabled = false
        }
        
        if let _ = mutatingSelf.placeholderView {
            mutatingSelf.placeholderView?.removeFromSuperview()
            mutatingSelf.placeholderView = nil
        }
        
        mutatingSelf.placeholderView = UIView.init(frame: frame ?? base.bounds)
        mutatingSelf.placeholderView?.backgroundColor = .white
        base.addSubview(mutatingSelf.placeholderView!)
        
        let imageView = UIImageView.init()
        imageView.contentMode = .scaleAspectFit
        mutatingSelf.placeholderView?.addSubview(imageView)
        imageView.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-10)
            make.size.equalTo(120)
        }
        
        let descLabel = UILabel.init()
        descLabel.font = UIFont.systemFont(ofSize: 14)
        descLabel.textColor = .gray
        mutatingSelf.placeholderView?.addSubview(descLabel)
        descLabel.snp.makeConstraints { (make) in
            make.centerX.equalTo(imageView)
            make.top.equalTo(imageView.snp.bottom).offset(10)
        }
        
        if let _ = target, let _ = selector {
            mutatingSelf.placeholderTarget = target
            mutatingSelf.placeholderSelector = selector
            
            let button = base.addPlaceholderViewButton()
            mutatingSelf.placeholderView?.addSubview(button)
            button.snp.makeConstraints { (make) in
                make.edges.equalToSuperview()
            }
        }
        
        switch type {
        case .noData:
            imageView.image = UIImage(named: imageName == nil ? "img_no_data" : imageName!)
            descLabel.text = text == nil ? "没有任何数据" : text!
            break
        case .noNetwork:
            imageView.image = UIImage(named: imageName == nil ? "img_no_wifi" : imageName!)
            descLabel.text = text == nil ? "网络错误" : text!
            break
        case .noLogin:
            // TODO: 未登录的样式展示
            break
        case .loading:
//            imageView.snp.updateConstraints { (make) in
//                make.size.equalTo(40)
//            }
//            imageView.image = UIImage.init(named: "ic_chat_send_loading")
//            let animation =  CABasicAnimation.init(keyPath: "transform.rotation.z")
//            animation.fromValue = 0.0
//            animation.toValue =  CGFloat(Double.pi*2)
//            animation.duration  = 1
//            animation.autoreverses = false;
//            animation.fillMode = .forwards
//            animation.isRemovedOnCompletion = false
//            animation.repeatCount = MAXFLOAT
//            imageView.layer.add(animation, forKey: "rotationAnimation")
            break
        case .custom(let customView):
            mutatingSelf.placeholderView?.addSubview(customView)
            customView.snp.makeConstraints { (make) in
                make.edges.equalToSuperview()
            }
            break
        }
        
        if style == .dark {
            //mutatingSelf.placeholderView?.backgroundColor = .white
            //descLabel.textColor = kYXColor_Text_Dark
        }
        
        return mutatingSelf.placeholderView!
    }
    
    ///移除占位图
    public func removePlaceholderView() {
        var mutatingSelf = self
        if let _ = mutatingSelf.placeholderView {
            mutatingSelf.placeholderView?.removeFromSuperview()
            mutatingSelf.placeholderView = nil
        }
    }
}

extension UIView {
    //占位图点击函数
    fileprivate func addPlaceholderViewButton() -> UIButton {
        let button = UIButton.init(type: .custom)
        button.addTarget(self, action: #selector(clickButtonAction(_:)), for: .touchUpInside)
        return button
    }
    
    @objc private func clickButtonAction(_ sender: UIButton) {
        if let target = self.he.placeholderTarget as? NSObject, let selector = self.he.placeholderSelector {
            target.perform(selector)
        }
        
        if self.isKind(of: UIScrollView.self) {
            (self as! UIScrollView).isScrollEnabled = self.he.originalScrollEnabled ?? false
        }
    }
}


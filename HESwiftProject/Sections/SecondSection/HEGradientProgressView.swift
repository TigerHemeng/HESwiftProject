//
//  HEGradientProgressView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2025/4/9.
//  Copyright © 2025 hemeng. All rights reserved.
//

import UIKit

class HEGradientProgressView: UIView {
    private lazy var volumeImageView: UIImageView = {
        let iv = UIImageView()
        //iv.image = UIImage(named: "")
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private lazy var progressContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .white.withAlphaComponent(0.2)
        view.layer.cornerRadius = 1.5
        view.clipsToBounds = true
        return view
    }()
    
    private let gradientLayer: CAGradientLayer = {
        let color = UIColor(red: 60.0/255.0, green: 158.0/255.0, blue: 255.0/255.0, alpha: 1.0)
        let layer = CAGradientLayer()
        layer.colors = [color.cgColor, UIColor.white.cgColor]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()
    
    private let maskLayer: CALayer = {
        let layer = CALayer()
        layer.backgroundColor = UIColor.black.cgColor
        return layer
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        updateFrame(frame)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        self.backgroundColor = .black.withAlphaComponent(0.5)
        self.addSubview(volumeImageView)
        self.addSubview(progressContainer)
        
        gradientLayer.mask = maskLayer
        progressContainer.layer.addSublayer(gradientLayer)
    }
    
    func updateFrame(_ frame: CGRect) {
        self.frame = frame
        self.layer.cornerRadius = frame.height / 2
        
        let iconWH: CGFloat = 24
        volumeImageView.frame = CGRect(x: 12, y: (frame.size.height - iconWH)/2, width: iconWH, height: iconWH)
        progressContainer.frame = CGRect(x: volumeImageView.frame.maxX+8.0, y: (frame.size.height - 3)/2, width: frame.width - (volumeImageView.frame.maxX+8.0) - 16.0, height: 3)
        gradientLayer.frame = progressContainer.bounds
        maskLayer.frame = CGRect(origin: .zero, size: CGSize(width: maskLayer.frame.width, height: progressContainer.bounds.height))
    }
    
    func setProgress(_ value: Float, animated: Bool = false) {
        let progress = max(0, min(1, value))
        
        CATransaction.begin()
        CATransaction.setDisableActions(!animated)
        maskLayer.frame.size.width = CGFloat(progress) * progressContainer.bounds.width
        CATransaction.commit()
    }
}

//
//  HEPhotoBrowserProgressView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/4.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class HEPhotoBrowserProgressView: UIView {
    private var shapeLayer = CAShapeLayer()
    private let progressLineWidth: CGFloat = 4
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        shapeLayer.frame = CGRect(origin: .zero, size: frame.size)
        shapeLayer.backgroundColor = UIColor.clear.cgColor
        shapeLayer.lineCap = .round
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = UIColor.white.cgColor
        shapeLayer.strokeStart = 0.0
        shapeLayer.strokeEnd = 0.0
        shapeLayer.lineWidth = progressLineWidth
        shapeLayer.path = createCircularPath().cgPath
        self.layer.addSublayer(shapeLayer)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func createCircularPath() -> UIBezierPath {
        // 计算圆心和半径
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = (min(bounds.width, bounds.height) - progressLineWidth) / 2
        
        // 创建路径
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -Double.pi/2, endAngle: -Double.pi/2 + Double.pi * 2.0, clockwise: true)
        
        return path
    }
    
    func setProgress(_ progress: CGFloat,animation:Bool = false) {
        // 禁用隐式动画
        CATransaction.begin()
        CATransaction.setDisableActions(!animation)
    
        shapeLayer.strokeEnd = progress

        CATransaction.commit()
  
    }
}

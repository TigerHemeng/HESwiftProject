//
//  HEShapeLayerGaugeView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/7/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

/*
 动效实现思路
 方案一（可以保证指针和圆点随progress同步，逻辑最简单）
 一根水平方向透明的PointLineLayer，center就是半圆的center，长度是圆盘的直径，指针和白色圆点都add到PointLineLayer上，这样只需要根据progress控制PointLineLayer的transform.rotation.x
 
 方案二 （只适合圆点，不适合指针）
 直接用 CAKeyframeAnimation设置path 移动圆点，让圆点的动画时长和曲线的 strokeEnd 动画时长完全一致（使用相同的 duration 和 beginTime），视觉上就是圆点领着线条走
 
 方案三
 在CADisplayLink 回调中，获取strokeEnd，通过layer.presentation().strokeEnd可以在动画过程中实时获取，再计算圆点位置、指针角度。
 注意：你不能通过 KVO（观察）来监听 presentationLayer，因为它是瞬时的、不断变化的拷贝。
 */

/// 半圆仪表盘
final class HEShapeLayerGaugeView: UIView {

    var progress: CGFloat = 0 {
        didSet {
            self.progressMaskLayer.strokeEnd = self.progress
        }
    }
    var startColor: UIColor = .systemYellow
    var endColor: UIColor = .systemGreen

    private let trackLayer = CAShapeLayer()
    private let progressGradientLayer = CAGradientLayer()
    private let progressMaskLayer = CAShapeLayer()
    /// 指向进度终点的指针
    private let pointerLayer = CAShapeLayer()
    /// 进度终点（白色圆点）
    private let endDotLayer = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.layer.addSublayer(self.trackLayer)
        self.layer.addSublayer(self.progressGradientLayer)
        self.progressGradientLayer.mask = self.progressMaskLayer
        self.layer.addSublayer(self.pointerLayer)
        self.layer.addSublayer(self.endDotLayer)
        self.endDotLayer.backgroundColor = UIColor.white.cgColor
        self.endDotLayer.cornerRadius = 3.5
        self.pointerLayer.fillColor = UIColor.clear.cgColor
        self.pointerLayer.lineCap = .round
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.reloadGauge()
    }

    func reloadGauge() {
        let bounds = self.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }

        let lineWidth: CGFloat = 7
        let radius = min(bounds.width, bounds.height * 2) / 2 - lineWidth
        let center = CGPoint(x: bounds.midX, y: bounds.midY + radius / 2)
        let startAngle = CGFloat.pi
        let endAngle: CGFloat = 0
        let clampedProgress = max(0, min(self.progress, 1))
        let progressAngle = startAngle * (1 + clampedProgress)

        let trackPath = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: true
        )
        self.trackLayer.path = trackPath.cgPath
        self.trackLayer.fillColor = UIColor.clear.cgColor
        self.trackLayer.strokeColor = UIColor.white.withAlphaComponent(0.1).cgColor
        self.trackLayer.lineWidth = lineWidth
        self.trackLayer.lineCap = .round

        // 这里控制mask进度有两种方式，一个是endAngle和progressAngle同步，另一个是endAngle设置终点的角度，通过strokeEnd属性来控制，这里考虑后续方便加动效，采用了strokeEnd控制
        let progressPath = trackPath /*UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: progressAngle,
            clockwise: true
        )*/
        self.progressMaskLayer.strokeStart = 0
        self.progressMaskLayer.strokeEnd = self.progress
        self.progressMaskLayer.path = progressPath.cgPath
        // --- 这里的设置决定了渐变色只显示在trackLayer，否则会填满半圆，核心是strokeColor属性决定的，可以注释这些属性调整lineWidth看不同效果 ---
        self.progressMaskLayer.fillColor = UIColor.clear.cgColor
        self.progressMaskLayer.strokeColor = UIColor.black.cgColor
        self.progressMaskLayer.lineWidth = lineWidth
        self.progressMaskLayer.lineCap = .round
        // --------

        self.progressGradientLayer.frame = bounds
        self.progressGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        self.progressGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        self.progressGradientLayer.colors = [self.startColor.cgColor, self.endColor.cgColor]

        let cosAngle = cos(progressAngle)
        let sinAngle = sin(progressAngle)
        let dotPoint = CGPoint(
            x: center.x + radius * cosAngle,
            y: center.y + radius * sinAngle
        )
        let dotSize: CGFloat = 7
        self.endDotLayer.frame = CGRect(
            x: dotPoint.x - dotSize / 2,
            y: dotPoint.y - dotSize / 2,
            width: dotSize,
            height: dotSize
        )
        self.endDotLayer.isHidden = clampedProgress <= 0

        if clampedProgress > 0 {
            let pointerOuterRadius = radius - lineWidth / 2 - 3
            let pointerInnerRadius = pointerOuterRadius - 9
            let pointerPath = UIBezierPath()
            pointerPath.move(to: CGPoint(
                x: center.x + pointerInnerRadius * cosAngle,
                y: center.y + pointerInnerRadius * sinAngle
            ))
            pointerPath.addLine(to: CGPoint(
                x: center.x + pointerOuterRadius * cosAngle,
                y: center.y + pointerOuterRadius * sinAngle
            ))
            self.pointerLayer.path = pointerPath.cgPath
            self.pointerLayer.strokeColor = self.endColor.cgColor
            self.pointerLayer.lineWidth = 1
            self.pointerLayer.isHidden = false
        } else {
            self.pointerLayer.path = nil
            self.pointerLayer.isHidden = true
        }
    }
}

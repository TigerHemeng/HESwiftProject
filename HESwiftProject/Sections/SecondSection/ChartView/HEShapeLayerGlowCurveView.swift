//
//  HEShapeLayerGlowCurveView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/7/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

/*
 shadowColor = endColor.cgColor

 作用：指定光晕的颜色。

 效果：如果 endColor 是红色，发出的光就是红光；是蓝色，就是蓝光。这决定了“发光的色调”。

 shadowRadius = 10

 作用：控制光晕的模糊程度和扩散范围。

 效果：值越大，光晕越模糊，向外扩散得越远，光线显得越“柔和”；值越小（如 1），边缘越锐利，更像实心的描边。10 是一个中等偏柔和的数值，适合做荧光棒或霓虹灯效果。

 shadowOpacity = 0.8

 作用：控制光晕的不透明度。

 效果：范围是 0.0（完全透明）到 1.0（完全不透明）。0.8 意味着光晕非常实、非常浓郁，色彩饱和度很高。如果觉得光太刺眼，可以调低到 0.4 ~ 0.6。

 shadowOffset = .zero

 作用：控制光晕相对于图层的偏移方向。

 效果：设置为 (.zero)，即 X 轴偏移 0，Y 轴偏移 0。

 关键点：常规阴影（如 Drop Shadow）通常会有 (0, 5) 的偏移来制造立体感，但发光效果必须保持偏移为 0。只有这样，光晕才会均匀地包裹在曲线的四周，而不是偏向某一侧。
 
 
 性能问题（必须设置 shadowPath）
 
 如果你设置了 glowLayer.strokeColor，实线会绘制在光晕的前面。如果你想要纯光晕（没有实心线，只有一坨模糊的光），可以将 glowLayer.strokeColor 设为透明，或者将 glowLayer.fillColor 和 strokeColor 都置为 nil，只保留阴影，这样界面上就只剩下一层朦胧的彩色光雾了。
 */


/// 弧形进度 + 外发光
final class HEShapeLayerGlowCurveView: UIView {

    var startColor: UIColor = .systemYellow
    var endColor: UIColor = .systemPurple
    var progress: CGFloat = 0

    private let glowLayer = CAShapeLayer()
    private let trackLayer = CAShapeLayer()
    private let progressGradientLayer = CAGradientLayer()
    private let progressMaskLayer = CAShapeLayer()
    private let endDotLayer = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        layer.addSublayer(glowLayer)
        layer.addSublayer(trackLayer)
        layer.addSublayer(progressGradientLayer)
        layer.addSublayer(endDotLayer)
        
        progressGradientLayer.mask = progressMaskLayer
        endDotLayer.backgroundColor = UIColor.white.cgColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        reloadCurve()
    }

    func reloadCurve() {
        let bounds = self.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }

        let lineWidth: CGFloat = 10
        let path = curvePath(in: bounds)
        let clampedProgress = max(0, min(progress, 1))

        trackLayer.path = path.cgPath
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.white.withAlphaComponent(0.1).cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round

        progressMaskLayer.path = path.cgPath
        progressMaskLayer.fillColor = UIColor.clear.cgColor
        progressMaskLayer.strokeColor = UIColor.black.cgColor
        progressMaskLayer.lineWidth = lineWidth
        progressMaskLayer.lineCap = .round
        progressMaskLayer.strokeStart = 0
        progressMaskLayer.strokeEnd = clampedProgress

        progressGradientLayer.frame = bounds
        progressGradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        progressGradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        progressGradientLayer.colors = [startColor.cgColor, endColor.cgColor]

        
        //let progressPath = trimmedCurvePath(in: bounds, progress: clampedProgress)
        glowLayer.path = path.cgPath
        glowLayer.strokeStart = 0
        glowLayer.strokeEnd = clampedProgress
        glowLayer.fillColor = UIColor.clear.cgColor
        glowLayer.strokeColor = endColor.withAlphaComponent(0.55).cgColor
        glowLayer.lineWidth = lineWidth
        glowLayer.lineCap = .round
        // shadow 光晕的参数效果见顶部的描述
        glowLayer.shadowColor = endColor.cgColor
        glowLayer.shadowRadius = 20
        glowLayer.shadowOpacity = 0.8
        glowLayer.shadowOffset = .zero
        glowLayer.shadowPath = glowLayer.path

        let endPoint = pointOnCurve(at: clampedProgress, in: bounds)
        let dotSize = lineWidth
        endDotLayer.frame = CGRect(
            x: endPoint.x - dotSize / 2,
            y: endPoint.y - dotSize / 2,
            width: dotSize,
            height: dotSize
        )
        endDotLayer.cornerRadius = dotSize / 2
    }

    private func curvePath(in bounds: CGRect) -> UIBezierPath {
        let start = curveStart(in: bounds)
        let end = curveEnd(in: bounds)
        let control = curveControl(in: bounds)
        let path = UIBezierPath()
        path.move(to: start)
        path.addQuadCurve(to: end, controlPoint: control)
        return path
    }

    private func trimmedCurvePath(in bounds: CGRect, progress: CGFloat) -> UIBezierPath {
        guard progress > 0 else { return UIBezierPath() }
        let start = curveStart(in: bounds)
        let end = curveEnd(in: bounds)
        let control = curveControl(in: bounds)
        let steps = max(2, Int(40 * progress))
        let path = UIBezierPath()
        for index in 0...steps {
            let ratio = progress * CGFloat(index) / CGFloat(steps)
            let point = quadPoint(start: start, control: control, end: end, t: ratio)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        return path
    }

    private func pointOnCurve(at progress: CGFloat, in bounds: CGRect) -> CGPoint {
        quadPoint(start: curveStart(in: bounds), control: curveControl(in: bounds), end: curveEnd(in: bounds), t: progress)
    }

    private func curveStart(in bounds: CGRect) -> CGPoint {
        CGPoint(x: 5, y: bounds.height * 0.6)
    }

    private func curveEnd(in bounds: CGRect) -> CGPoint {
        CGPoint(x: bounds.width - 5, y: bounds.height * 0.6)
    }

    private func curveControl(in bounds: CGRect) -> CGPoint {
        CGPoint(x: bounds.midX, y: bounds.height * 0.35)
    }

    private func quadPoint(start: CGPoint, control: CGPoint, end: CGPoint, t: CGFloat) -> CGPoint {
        let inverse = 1 - t
        let x = inverse * inverse * start.x + 2 * inverse * t * control.x + t * t * end.x
        let y = inverse * inverse * start.y + 2 * inverse * t * control.y + t * t * end.y
        return CGPoint(x: x, y: y)
    }
}

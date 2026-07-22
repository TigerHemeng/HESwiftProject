//
//  HEShapeLayerSparklineView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/7/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

/// 折线 + 区间高亮 + 上下虚线
final class HEShapeLayerSparklineView: UIView {
    
    var themeColor: UIColor = .systemGreen
    var values: [Double] = []
    var highlightStartIndex: Int = 0
    var highlightEndIndex: Int = 0
    var topText: String = "" {
        didSet {
            self.topLabel.text = topText
        }
    }
    
    private let highlightGradientLayer = CAGradientLayer()
    private let highlightMaskLayer = CAShapeLayer()
    private let lineLayer = CAShapeLayer()
    private let topLineLayer = CAShapeLayer()
    private let bottomLineLayer = CAShapeLayer()
    private let endDotLayer = CALayer()
    
    private lazy var topLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.white.withAlphaComponent(0.4)
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.setupLayers()
        self.addSubview(self.topLabel)
        self.topLabel.snp.makeConstraints { make in
            make.trailing.top.equalToSuperview()
            make.height.equalTo(17)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupLayers() {
        self.highlightGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        self.highlightGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        self.layer.addSublayer(self.highlightGradientLayer)
        self.highlightGradientLayer.mask = self.highlightMaskLayer
        
        self.lineLayer.fillColor = UIColor.clear.cgColor
        self.lineLayer.lineWidth = 3
        self.lineLayer.lineCap = .round
        self.lineLayer.lineJoin = .round
        self.lineLayer.strokeColor = HEColor(hexStr: "35383F").cgColor
        self.layer.addSublayer(self.lineLayer)
        
        self.topLineLayer.fillColor = UIColor.clear.cgColor
        self.topLineLayer.lineWidth = 0.5
        self.topLineLayer.lineDashPattern = [4, 3]
        self.topLineLayer.strokeColor = UIColor.white.withAlphaComponent(0.15).cgColor
        self.layer.addSublayer(self.topLineLayer)
        
        self.bottomLineLayer.fillColor = UIColor.clear.cgColor
        self.bottomLineLayer.lineWidth = 0.5
        self.bottomLineLayer.lineDashPattern = [4, 3]
        self.bottomLineLayer.strokeColor = UIColor.white.withAlphaComponent(0.15).cgColor
        self.layer.addSublayer(self.bottomLineLayer)
        
        self.endDotLayer.backgroundColor = UIColor.white.cgColor
        self.endDotLayer.cornerRadius = 3
        self.layer.addSublayer(endDotLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.reloadChart()
    }
    
    func reloadChart() {
        let bounds = self.bounds
        guard bounds.width > 0, bounds.height > 0, self.values.count >= 2 else {
            self.lineLayer.path = nil
            self.highlightMaskLayer.path = nil
            self.topLineLayer.path = nil
            self.bottomLineLayer.path = nil
            return
        }
        
        let highlightColor = self.themeColor
        self.highlightGradientLayer.colors = [
            highlightColor.withAlphaComponent(1).cgColor,
            highlightColor.withAlphaComponent(1).cgColor
        ]
        
        let chartTop: CGFloat = 17
        let chartHeight = max(bounds.height - chartTop, 1)
        let width = bounds.width
        
        let minValue = self.values.min() ?? 0
        var maxValue = self.values.max() ?? 0
        if abs(maxValue - minValue) < 0.001 { maxValue = minValue + 1 }
        
        let points = self.values.enumerated().map { index, value -> CGPoint in
            let x = width * CGFloat(index) / CGFloat(self.values.count - 1)
            let y = chartTop + chartHeight * (1 - CGFloat((value - minValue) / (maxValue - minValue)))
            return CGPoint(x: x, y: y)
        }
        
        let chartFrame = bounds
        self.lineLayer.frame = chartFrame
        self.highlightGradientLayer.frame = chartFrame
        self.highlightMaskLayer.frame = chartFrame
        self.topLineLayer.frame = chartFrame
        self.bottomLineLayer.frame = chartFrame
        
        let linePath = self.smoothLinePath(with: points)
        self.lineLayer.path = linePath.cgPath
        
        // 绘制高亮光柱的路径
        let startIndex = max(0, min(self.highlightStartIndex, self.values.count - 1))
        let endIndex = max(startIndex, min(self.highlightEndIndex, self.values.count - 1))
        let startX = points[startIndex].x
        let endX = points[endIndex].x
        let highlightPath = UIBezierPath()
        highlightPath.move(to: CGPoint(x: startX, y: bounds.maxY))
        highlightPath.addLine(to: points[startIndex])
        for index in startIndex+1...endIndex {
            // 折线上point的连接方式要和lineLayer路径绘制的方式保持一致
            let previous = points[index - 1]
            let point = points[index]
            let controlX = (previous.x + point.x) / 2
            highlightPath.addCurve(
                to: point,
                controlPoint1: CGPoint(x: controlX, y: previous.y),
                controlPoint2: CGPoint(x: controlX, y: point.y)
            )
        }
        highlightPath.addLine(to: CGPoint(x: endX, y: bounds.maxY))
        highlightPath.close()
        self.highlightMaskLayer.path = highlightPath.cgPath
        
        // 顶部虚线绘制路径
        let topLinePath = UIBezierPath()
        topLinePath.move(to: CGPoint(x: 0, y: chartTop))
        topLinePath.addLine(to: CGPoint(x: width, y: chartTop))
        self.topLineLayer.path = topLinePath.cgPath
        
        // 底部虚线绘制路径
        let bottomY = bounds.height
        let bottomLinePath = UIBezierPath()
        bottomLinePath.move(to: CGPoint(x: 0, y: bottomY))
        bottomLinePath.addLine(to: CGPoint(x: width, y: bottomY))
        self.bottomLineLayer.path = bottomLinePath.cgPath
        
        if let endPoint = points.last {
            let dotDiameter: CGFloat = 6
            self.endDotLayer.frame = CGRect(
                x: endPoint.x - dotDiameter / 2,
                y: endPoint.y - dotDiameter / 2,
                width: dotDiameter,
                height: dotDiameter
            )
        }
    }
    
    private func smoothLinePath(with points: [CGPoint]) -> UIBezierPath {
        let path = UIBezierPath()
        guard let first = points.first else { return path }
        var previous = first
        path.move(to: previous)
        guard points.count > 1 else { return path }
        for index in 1..<points.count {
            let point = points[index]
            let controlX = (previous.x + point.x) / 2
            path.addCurve(
                to: point,
                controlPoint1: CGPoint(x: controlX, y: previous.y),
                controlPoint2: CGPoint(x: controlX, y: point.y)
            )
            previous = point
        }
        return path
    }
}

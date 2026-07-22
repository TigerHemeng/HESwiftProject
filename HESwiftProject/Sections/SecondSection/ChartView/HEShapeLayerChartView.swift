//
//  HEShapeLayerChartView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/7/16.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit
import SnapKit

/*
 渲染流程概览：
 1. 计算包含 0 的 Y 轴范围，并定位 0 基线（baselineLayer）
 2. 将采样点展开为过零点序列（expandedPoints），支持正负穿越分段
 3. 折线用平滑贝塞尔曲线；填充用直线分段 + 基线围合的 mask
 4. 正值/负值分别走 positiveFill / negativeFill 两层渐变
 5. 无负值时额外绘制最大值顶部虚线（maxValueLineLayer）与 maxValueLabel
 
 values 只含正值绘制都在baseline上方区域，有负值时，baseline上下区域都会绘制，可以测试下面两组数据
 values = [11, 22, 33, 44, 55, 44, 22, 11, 0]
 values = [11, 33, 3, -4, -55, -10, 22, 11, 0]
 */


/// 支持包含负数的values，波峰和基线形成的闭合区间有渐变色效果
final class HEShapeLayerChartView: UIView {

    var themeColor: UIColor = .systemGreen
    var values: [Double] = []
    var showsAxisLabels: Bool = true {
        didSet {
            startTimeLabel.isHidden = !showsAxisLabels
            endTimeLabel.isHidden = !showsAxisLabels
            updateMaxValueAxisVisibility()
        }
    }

    /// 基线上方区域渐变（曲线到 0 基线之间）
    private let positiveFillGradientLayer = CAGradientLayer()
    private let positiveFillMaskLayer = CAShapeLayer()
    /// 基线下方区域渐变（0 基线到曲线之间）
    private let negativeFillGradientLayer = CAGradientLayer()
    private let negativeFillMaskLayer = CAShapeLayer()
    /// value = 0 对应的横向虚线
    private let baselineLayer = CAShapeLayer()
    /// 全为正数时，最大值对应的顶部横向虚线
    private let maxValueLineLayer = CAShapeLayer()
    /// 折线主体
    private let lineLayer = CAShapeLayer()
    /// 折线终点白色圆点
    private let endDotLayer = CALayer()

    private lazy var startTimeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.white.withAlphaComponent(0.2)
        label.text = "00:00"
        return label
    }()

    private lazy var endTimeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.white.withAlphaComponent(0.2)
        label.text = "Now"
        return label
    }()

    private lazy var maxValueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor.white.withAlphaComponent(0.4)
        label.text = "0Wh"
        label.isHidden = true
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        self.setupLayers()
        self.setupAxisLabels()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayers() {
        // 正负分区各用一层渐变 + mask，便于分别控制上下填充区域
        self.positiveFillGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        self.positiveFillGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        self.layer.addSublayer(self.positiveFillGradientLayer)
        self.positiveFillGradientLayer.mask = self.positiveFillMaskLayer

        self.negativeFillGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        self.negativeFillGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        self.layer.addSublayer(self.negativeFillGradientLayer)
        self.negativeFillGradientLayer.mask = self.negativeFillMaskLayer

        self.baselineLayer.fillColor = UIColor.clear.cgColor
        self.baselineLayer.lineWidth = 0.5
        self.baselineLayer.lineDashPattern = [4, 3]
        self.layer.addSublayer(self.baselineLayer)

        self.maxValueLineLayer.fillColor = UIColor.clear.cgColor
        self.maxValueLineLayer.lineWidth = 0.5
        self.maxValueLineLayer.lineDashPattern = [4, 3]
        self.maxValueLineLayer.isHidden = true
        self.layer.addSublayer(self.maxValueLineLayer)

        self.lineLayer.fillColor = UIColor.clear.cgColor
        self.lineLayer.lineWidth = 3
        self.lineLayer.lineCap = .round
        self.lineLayer.lineJoin = .round
        self.layer.addSublayer(self.lineLayer)
        
        self.endDotLayer.backgroundColor = UIColor.white.cgColor
        self.endDotLayer.cornerRadius = 3
        self.layer.addSublayer(self.endDotLayer)
    }

    private func setupAxisLabels() {
        self.addSubview(self.startTimeLabel)
        self.addSubview(self.endTimeLabel)
        self.addSubview(self.maxValueLabel)

        self.startTimeLabel.snp.makeConstraints { make in
            make.leading.bottom.equalToSuperview()
            make.height.equalTo(17)
        }
        self.endTimeLabel.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview()
            make.height.equalTo(17)
        }
        self.maxValueLabel.snp.makeConstraints { make in
            make.trailing.top.equalToSuperview()
            make.height.equalTo(17)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.reloadChart()
    }

    // MARK: - Chart Geometry

    /// 是否存在负值；有负值时走「0 基线 + 上下分区」模式，无负值时额外展示最大值顶部虚线
    private var containsNegativeValue: Bool {
        self.values.contains { $0 < 0 }
    }

    /// 最大值 Y 轴标签与顶部虚线同步显隐
    private func updateMaxValueAxisVisibility() {
        let showMaxAxis = self.showsAxisLabels && !self.containsNegativeValue
        self.maxValueLabel.isHidden = !showMaxAxis
        self.maxValueLineLayer.isHidden = !showMaxAxis
    }

    /// 将数据值映射到绘图区 Y 坐标（值越大，Y 越靠上）
    private func yForValue(_ value: CGFloat,
                           rangeMin: CGFloat,
                           rangeMax: CGFloat,
                           chartTop: CGFloat,
                           chartHeight: CGFloat) -> CGFloat {
        var range = rangeMax - rangeMin
        if range < 0.0001 {
            range = 1
        }
        return chartTop + chartHeight * (1 - (value - rangeMin) / range)
    }

    /// 计算相邻两点之间穿越 value = 0 的插值点（线性插值）
    /// ratio 推导：startValue + t * (endValue - startValue) = 0  =>  t = startValue / (startValue - endValue)
    private func crossingPoint(startValue: CGFloat,
                               endValue: CGFloat,
                               startX: CGFloat,
                               endX: CGFloat,
                               baselineY: CGFloat) -> CGPoint {
        let delta = startValue - endValue
        var ratio = abs(delta) < 0.0001 ? 0 : (startValue / delta)
        ratio = max(0, min(1, ratio))
        return CGPoint(x: startX + (endX - startX) * ratio, y: baselineY)
    }

    /// 将原始采样点展开为「含过零点」的点列
    private func expandedPoints(width: CGFloat,
                                rangeMin: CGFloat,
                                rangeMax: CGFloat,
                                chartTop: CGFloat,
                                chartHeight: CGFloat,
                                baselineY: CGFloat) -> [CGPoint] {
        var points: [CGPoint] = []
        let count = self.values.count
        for index in 0..<count {
            let value = self.values[index]
            let x = width * CGFloat(index) / CGFloat(max(count - 1, 1))
            let currentPoint = CGPoint(
                x: x,
                y: self.yForValue(value, rangeMin: rangeMin, rangeMax: rangeMax, chartTop: chartTop, chartHeight: chartHeight)
            )

            if let previousPoint = points.last {
                let previousValue = self.values[index - 1]
                let previousAbove = previousValue >= 0
                let currentAbove = value >= 0
                // 符号发生变化时，先插入过零点，再追加当前采样点
                if previousAbove != currentAbove {
                    let crossing = self.crossingPoint(
                        startValue: previousValue,
                        endValue: value,
                        startX: previousPoint.x,
                        endX: x,
                        baselineY: baselineY
                    )
                    points.append(crossing)
                }
            }
            points.append(currentPoint)
        }
        return points
    }

    /// 用分段三次贝塞尔曲线平滑折线（控制点取相邻点 X 中点，保持 Y 不变）
    private func smoothLinePath(with points: [CGPoint]) -> UIBezierPath {
        let linePath = UIBezierPath()
        guard let first = points.first else { return linePath }
        var previousPoint = first
        linePath.move(to: previousPoint)
        guard points.count > 1 else { return linePath }

        for index in 1..<points.count {
            let point = points[index]
            let controlX = (previousPoint.x + point.x) / 2
            linePath.addCurve(to: point,
                              controlPoint1: CGPoint(x: controlX, y: previousPoint.y),
                              controlPoint2: CGPoint(x: controlX, y: point.y))
            previousPoint = point
        }
        return linePath
    }

    /// 将曲线段与 0 基线围成封闭区域，用于填充 mask
    private func appendSegmentPath(_ path: UIBezierPath,
                                   startPoint: CGPoint,
                                   endPoint: CGPoint,
                                   baselineY: CGFloat) {
        if abs(startPoint.x - endPoint.x) < 0.0001 {
            return
        }
        path.move(to: startPoint)
        path.addLine(to: endPoint)
        path.addLine(to: CGPoint(x: endPoint.x, y: baselineY))
        path.addLine(to: CGPoint(x: startPoint.x, y: baselineY))
        path.close()
    }

    /// 按基线上下拆分填充路径
    private func fillPath(with points: [CGPoint], baselineY: CGFloat, isAbove: Bool) -> UIBezierPath {
        let fillPath = UIBezierPath()
        guard points.count > 1 else { return fillPath }

        for index in 1..<points.count {
            let startPoint = points[index - 1]
            let endPoint = points[index]

            // 0.5pt 容差：避免浮点误差导致点被误判到基线另一侧
            let startOnBaseline = abs(startPoint.y - baselineY) < 0.5
            let endOnBaseline = abs(endPoint.y - baselineY) < 0.5
            let startAbove = startPoint.y < baselineY - 0.5
            let endAbove = endPoint.y < baselineY - 0.5
            let startBelow = startPoint.y > baselineY + 0.5
            let endBelow = endPoint.y > baselineY + 0.5

            let shouldFill: Bool
            if isAbove {
                // 基线上方：上->上、上->基线、基线->上
                shouldFill = (startAbove && (endAbove || endOnBaseline)) || (startOnBaseline && endAbove)
            } else {
                // 基线下方：下->下、下->基线、基线->下
                shouldFill = (startBelow && (endBelow || endOnBaseline)) || (startOnBaseline && endBelow)
            }
            if shouldFill {
                self.appendSegmentPath(fillPath, startPoint: startPoint, endPoint: endPoint, baselineY: baselineY)
            }
        }
        return fillPath
    }

    // MARK: - Reload

    func reloadChart() {
        let bounds = self.bounds
        if bounds.isEmpty || self.values.count < 2 {
            self.lineLayer.path = nil
            self.positiveFillMaskLayer.path = nil
            self.negativeFillMaskLayer.path = nil
            self.baselineLayer.path = nil
            self.maxValueLineLayer.path = nil
            self.updateMaxValueAxisVisibility()
            return
        }

        let hasNegativeValue = self.containsNegativeValue
        self.updateMaxValueAxisVisibility()

        let lineColor = self.themeColor
        self.lineLayer.strokeColor = lineColor.cgColor
        let axisLineColor = UIColor.white.withAlphaComponent(0.15)
        self.baselineLayer.strokeColor = axisLineColor.cgColor
        self.maxValueLineLayer.strokeColor = axisLineColor.cgColor

        // 上方区域：从上向下渐隐；下方区域：从下向上渐隐
        self.positiveFillGradientLayer.colors = [
            lineColor.withAlphaComponent(0.2).cgColor,
            lineColor.withAlphaComponent(0).cgColor
        ]
        self.negativeFillGradientLayer.colors = [
            lineColor.withAlphaComponent(0).cgColor,
            lineColor.withAlphaComponent(0.2).cgColor
        ]

        let width = bounds.width
        let height = bounds.height
        let chartTop: CGFloat = 0
        // 底部预留给时间轴标签（00:00 / Now）
        let chartBottom: CGFloat = self.showsAxisLabels ? 17 : 0
        let chartHeight = max(height - chartTop - chartBottom, 1)

        var minValue: CGFloat = 0
        var maxValue: CGFloat = 0
        for value in self.values {
            minValue = min(minValue, value)
            maxValue = max(maxValue, value)
        }
        // Y 轴范围强制包含 0，确保 0 基线始终落在可视区域内
        let rangeMin = min(minValue, 0)
        var rangeMax = max(maxValue, 0)
        if abs(rangeMax - rangeMin) < 0.0001 {
            rangeMax = rangeMin + 1
        }

        let baselineY = self.yForValue(0, rangeMin: rangeMin, rangeMax: rangeMax, chartTop: chartTop, chartHeight: chartHeight)
        let points = self.expandedPoints(
            width: width,
            rangeMin: rangeMin,
            rangeMax: rangeMax,
            chartTop: chartTop,
            chartHeight: chartHeight,
            baselineY: baselineY
        )

        let linePath = self.smoothLinePath(with: points)
        let positiveFillPath = self.fillPath(with: points, baselineY: baselineY, isAbove: true)
        let negativeFillPath = self.fillPath(with: points, baselineY: baselineY, isAbove: false)

        let baselinePath = UIBezierPath()
        baselinePath.move(to: CGPoint(x: 0, y: baselineY))
        baselinePath.addLine(to: CGPoint(x: width, y: baselineY))

        var maxValueLinePath: UIBezierPath?
        if !hasNegativeValue {
            // 全为正数：顶部虚线对应最大值，底部虚线对应 0
            let maxLineY = self.yForValue(maxValue, rangeMin: rangeMin, rangeMax: rangeMax, chartTop: chartTop, chartHeight: chartHeight)
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 0, y: maxLineY))
            path.addLine(to: CGPoint(x: width, y: maxLineY))
            maxValueLinePath = path
            self.maxValueLabel.text = String(format: "%.fWh", maxValue)
        }

        let lineLayerFrame = CGRect(x: 0, y: chartTop, width: bounds.width, height: chartHeight)
        self.positiveFillGradientLayer.frame = lineLayerFrame
        self.positiveFillMaskLayer.frame = lineLayerFrame
        self.negativeFillGradientLayer.frame = lineLayerFrame
        self.negativeFillMaskLayer.frame = lineLayerFrame
        self.baselineLayer.frame = lineLayerFrame
        self.maxValueLineLayer.frame = lineLayerFrame
        self.lineLayer.frame = lineLayerFrame
        self.endDotLayer.frame = lineLayerFrame
        
        self.positiveFillGradientLayer.locations = [0, NSNumber(value: (baselineY-chartTop)/chartHeight)]
        self.negativeFillGradientLayer.locations = [NSNumber(value: (baselineY-chartTop)/chartHeight), 1.0]

        self.positiveFillMaskLayer.path = positiveFillPath.cgPath
        self.negativeFillMaskLayer.path = negativeFillPath.cgPath
        self.baselineLayer.path = baselinePath.cgPath
        self.maxValueLineLayer.path = maxValueLinePath?.cgPath
        self.lineLayer.path = linePath.cgPath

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
}

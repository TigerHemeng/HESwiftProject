//
//  LiquidGradientAuraView.swift
//  HESwiftProject
//
//  Created by mac on 2026/7/21.
//  Copyright © 2026 hemeng. All rights reserved.
//

import UIKit

/// CAGradientLayer 彩色流动光晕：
/// - 底层 2 色渐变铺满，保证区域始终有色
/// - 上层多块径向渐变：尺寸 / 位置 / 透明度持续变化
/// - 圆心（layer 中心）始终限制在动画区域内
final class LiquidGradientAuraView: UIView {

    var speed: CGFloat = 1.0 {
        didSet { /* DisplayLink 每帧读 speed，无需重启 */ }
    }

    private struct BlobConfig {
        let colors: [UIColor]
        let baseCenter: CGPoint   // 归一化 0~1
        let baseSize: CGSize      // 相对 min(w,h) 的比例
        let sizeAmplitude: CGFloat
        let moveAmplitude: CGSize
        let phase: CGFloat
        let frequency: CGFloat
        let opacityRange: ClosedRange<CGFloat>
    }

    /// 调色板（与 Mesh 方位接近）
    private let palette = (
        red: UIColor(red: 1.00, green: 0.28, blue: 0.18, alpha: 1),
        orange: UIColor(red: 1.00, green: 0.55, blue: 0.12, alpha: 1),
        yellow: UIColor(red: 1.00, green: 0.88, blue: 0.12, alpha: 1),
        green: UIColor(red: 0.25, green: 0.95, blue: 0.45, alpha: 1),
        cyan: UIColor(red: 0.12, green: 0.78, blue: 0.95, alpha: 1),
        blue: UIColor(red: 0.20, green: 0.35, blue: 0.98, alpha: 1),
        purple: UIColor(red: 0.58, green: 0.18, blue: 0.95, alpha: 1),
        magenta: UIColor(red: 0.95, green: 0.20, blue: 0.65, alpha: 1)
    )

    private lazy var blobConfigs: [BlobConfig] = [
        .init(colors: [palette.red, palette.orange.withAlphaComponent(0)],
              baseCenter: .init(x: 0.28, y: 0.28), baseSize: .init(width: 1.15, height: 1.05),
              sizeAmplitude: 0.22, moveAmplitude: .init(width: 0.18, height: 0.14),
              phase: 0.2, frequency: 0.55, opacityRange: 0.55...0.95),
        .init(colors: [palette.yellow, palette.orange.withAlphaComponent(0)],
              baseCenter: .init(x: 0.72, y: 0.30), baseSize: .init(width: 1.20, height: 1.10),
              sizeAmplitude: 0.25, moveAmplitude: .init(width: 0.16, height: 0.16),
              phase: 1.3, frequency: 0.62, opacityRange: 0.50...0.92),
        .init(colors: [palette.cyan, palette.blue.withAlphaComponent(0)],
              baseCenter: .init(x: 0.55, y: 0.72), baseSize: .init(width: 1.25, height: 1.15),
              sizeAmplitude: 0.20, moveAmplitude: .init(width: 0.18, height: 0.12),
              phase: 2.1, frequency: 0.48, opacityRange: 0.55...0.95),
        .init(colors: [palette.purple, palette.magenta.withAlphaComponent(0)],
              baseCenter: .init(x: 0.22, y: 0.62), baseSize: .init(width: 1.18, height: 1.20),
              sizeAmplitude: 0.24, moveAmplitude: .init(width: 0.14, height: 0.16),
              phase: 0.7, frequency: 0.52, opacityRange: 0.50...0.90),
        .init(colors: [palette.magenta, palette.red.withAlphaComponent(0)],
              baseCenter: .init(x: 0.42, y: 0.42), baseSize: .init(width: 1.05, height: 1.00),
              sizeAmplitude: 0.18, moveAmplitude: .init(width: 0.20, height: 0.18),
              phase: 2.8, frequency: 0.70, opacityRange: 0.45...0.85),
        .init(colors: [palette.green, palette.cyan.withAlphaComponent(0)],
              baseCenter: .init(x: 0.78, y: 0.58), baseSize: .init(width: 1.10, height: 1.05),
              sizeAmplitude: 0.20, moveAmplitude: .init(width: 0.15, height: 0.14),
              phase: 1.8, frequency: 0.58, opacityRange: 0.50...0.88),
    ]

    private let baseLayerA = CAGradientLayer()
    private let baseLayerB = CAGradientLayer()
    private var blobLayers: [CAGradientLayer] = []
    private var displayLink: CADisplayLink?
    private var startTime: CFTimeInterval = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isUserInteractionEnabled = false
        backgroundColor = .black
        clipsToBounds = true
        setupBaseLayers()
        setupBlobLayers()
    }

    deinit {
        tearDown()
    }

    /// 切换方案时主动销毁动画
    func tearDown() {
        displayLink?.invalidate()
        displayLink = nil
        blobLayers.forEach { $0.removeFromSuperlayer() }
        blobLayers.removeAll()
        baseLayerA.removeFromSuperlayer()
        baseLayerB.removeFromSuperlayer()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startAnimating()
        } else {
            displayLink?.invalidate()
            displayLink = nil
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 1, bounds.height > 1 else { return }
        layoutBaseLayers()
        if blobLayers.isEmpty {
            setupBlobLayers()
        }
        updateBlobs(at: CACurrentMediaTime() - startTime)
    }

    // MARK: - Base fill（2 色铺底，保证区域始终填满）

    private func setupBaseLayers() {
        // 底层：紫 → 蓝，斜向铺满
        baseLayerA.type = .axial
        baseLayerA.colors = [
            palette.purple.cgColor,
            palette.blue.cgColor
        ]
        baseLayerA.startPoint = CGPoint(x: 0, y: 0.2)
        baseLayerA.endPoint = CGPoint(x: 1, y: 0.9)
        layer.addSublayer(baseLayerA)

        // 第二层：黄 → 青，反向斜向，半透明叠色
        baseLayerB.type = .axial
        baseLayerB.colors = [
            palette.yellow.withAlphaComponent(0.85).cgColor,
            palette.cyan.withAlphaComponent(0.75).cgColor
        ]
        baseLayerB.startPoint = CGPoint(x: 1, y: 0)
        baseLayerB.endPoint = CGPoint(x: 0.1, y: 1)
        baseLayerB.opacity = 0.75
        layer.addSublayer(baseLayerB)
    }

    private func layoutBaseLayers() {
        // 略溢出，避免边缘露黑
        let inset: CGFloat = -20
        let frame = bounds.insetBy(dx: inset, dy: inset)
        baseLayerA.frame = frame
        baseLayerB.frame = frame
    }

    // MARK: - Floating blobs

    private func setupBlobLayers() {
        blobLayers.forEach { $0.removeFromSuperlayer() }
        blobLayers.removeAll()

        for config in blobConfigs {
            let gradient = CAGradientLayer()
            gradient.type = .radial
            // 圆心在 layer 本地中心；移动靠改 frame，保证视觉圆心 = frame.mid
            gradient.startPoint = CGPoint(x: 0.5, y: 0.5)
            gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
            gradient.colors = config.colors.map { $0.cgColor }
            gradient.locations = [0, 1] as [NSNumber]
            gradient.opacity = Float(config.opacityRange.lowerBound)
            // 柔边：圆形裁切 + 自身透明边缘
            gradient.cornerRadius = 0
            gradient.masksToBounds = false
            layer.addSublayer(gradient)
            blobLayers.append(gradient)
        }
    }

    private func updateBlobs(at time: CFTimeInterval) {
        let size = bounds.size
        guard size.width > 1, size.height > 1 else { return }
        let minSide = min(size.width, size.height)
        let t = CGFloat(time) * speed

        for (index, config) in blobConfigs.enumerated() {
            guard index < blobLayers.count else { break }
            let blob = blobLayers[index]
            let phase = t * config.frequency + config.phase

            // 尺寸脉动
            let sizeScale = 1.0
                + config.sizeAmplitude * sin(phase)
                + config.sizeAmplitude * 0.35 * cos(phase * 1.4)
            let blobW = minSide * config.baseSize.width * sizeScale
            let blobH = minSide * config.baseSize.height * sizeScale

            // 位置漂移
            var cx = (config.baseCenter.x
                + config.moveAmplitude.width * sin(phase)
                + config.moveAmplitude.width * 0.4 * cos(phase * 1.6)) * size.width
            var cy = (config.baseCenter.y
                + config.moveAmplitude.height * cos(phase * 1.1)
                + config.moveAmplitude.height * 0.35 * sin(phase * 1.35)) * size.height

            // 圆心必须落在动画区域内
            cx = min(size.width, max(0, cx))
            cy = min(size.height, max(0, cy))

            blob.bounds = CGRect(x: 0, y: 0, width: blobW, height: blobH)
            blob.position = CGPoint(x: cx, y: cy)
            // 径向端点随轻微旋转感微调，避免死板
            let endX = 0.92 + 0.08 * sin(phase * 0.7)
            let endY = 0.92 + 0.08 * cos(phase * 0.9)
            blob.endPoint = CGPoint(x: endX, y: endY)

            // 透明度变化
            let opacitySpan = config.opacityRange.upperBound - config.opacityRange.lowerBound
            let opacity = config.opacityRange.lowerBound
                + opacitySpan * (0.5 + 0.5 * sin(phase * 0.85 + 0.4))
            blob.opacity = Float(opacity)
        }

        // 底层两色也做缓慢透明度呼吸，但仍保持铺满
        baseLayerB.opacity = Float(0.55 + 0.25 * sin(t * 0.35))
        baseLayerA.opacity = Float(0.85 + 0.15 * cos(t * 0.28))
    }

    // MARK: - DisplayLink

    private func startAnimating() {
        displayLink?.invalidate()
        startTime = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func tick(_ link: CADisplayLink) {
        updateBlobs(at: link.timestamp - startTime)
    }
}

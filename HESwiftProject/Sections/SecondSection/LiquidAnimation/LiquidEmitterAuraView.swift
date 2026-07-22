//
//  LiquidEmitterAuraView.swift
//  HESwiftProject
//
//  Created by mac on 2026/7/21.
//  Copyright © 2026 hemeng. All rights reserved.
//

import UIKit

/// 用多组 CAEmitterLayer 铺色：每色一团领地，粒子用 createFlareImage，总数约 ≤200。
final class LiquidEmitterAuraView: UIView {

    var speed: CGFloat = 1.0 {
        didSet { restartDriftIfNeeded() }
    }

    private let maxConcurrentParticles: Float = 200
    private let particleLifetime: Float = 3.0

    private struct Cluster {
        let color: UIColor
        let base: CGPoint
        let amplitude: CGSize
        let phase: CGFloat
        let frequency: CGFloat
    }

    /// 3×3 铺满容器，相邻色团重叠，减少空洞
    private let clusters: [Cluster] = [
        .init(color: UIColor(red: 1.00, green: 0.32, blue: 0.20, alpha: 1),
              base: .init(x: 0.18, y: 0.22), amplitude: .init(width: 0.10, height: 0.08),
              phase: 0.3, frequency: 0.50),
        .init(color: UIColor(red: 1.00, green: 0.70, blue: 0.12, alpha: 1),
              base: .init(x: 0.50, y: 0.18), amplitude: .init(width: 0.12, height: 0.08),
              phase: 1.2, frequency: 0.55),
        .init(color: UIColor(red: 1.00, green: 0.92, blue: 0.15, alpha: 1),
              base: .init(x: 0.82, y: 0.24), amplitude: .init(width: 0.10, height: 0.10),
              phase: 2.1, frequency: 0.48),

        .init(color: UIColor(red: 0.95, green: 0.22, blue: 0.60, alpha: 1),
              base: .init(x: 0.16, y: 0.52), amplitude: .init(width: 0.10, height: 0.12),
              phase: 0.8, frequency: 0.52),
        .init(color: UIColor(red: 0.45, green: 0.85, blue: 0.95, alpha: 1),
              base: .init(x: 0.50, y: 0.50), amplitude: .init(width: 0.12, height: 0.12),
              phase: 1.9, frequency: 0.60),
        .init(color: UIColor(red: 0.35, green: 0.95, blue: 0.40, alpha: 1),
              base: .init(x: 0.84, y: 0.52), amplitude: .init(width: 0.10, height: 0.12),
              phase: 2.7, frequency: 0.58),

        .init(color: UIColor(red: 0.55, green: 0.20, blue: 0.95, alpha: 1),
              base: .init(x: 0.22, y: 0.82), amplitude: .init(width: 0.10, height: 0.08),
              phase: 0.5, frequency: 0.46),
        .init(color: UIColor(red: 0.15, green: 0.40, blue: 0.98, alpha: 1),
              base: .init(x: 0.50, y: 0.84), amplitude: .init(width: 0.12, height: 0.08),
              phase: 1.5, frequency: 0.50),
        .init(color: UIColor(red: 0.12, green: 0.80, blue: 0.90, alpha: 1),
              base: .init(x: 0.80, y: 0.80), amplitude: .init(width: 0.10, height: 0.08),
              phase: 2.4, frequency: 0.54),
    ]

    private var emitters: [CAEmitterLayer] = []
    private var displayLink: CADisplayLink?
    private var startTime: CFTimeInterval = 0
    private lazy var flareImage: CGImage? = createFlareImage()?.cgImage
    private var didBootstrap = false

    private var birthRatePerColor: Float {
        maxConcurrentParticles / (particleLifetime * Float(max(clusters.count, 1)))
    }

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
        buildEmitters()
    }

    deinit {
        displayLink?.invalidate()
    }

    /// 主动停掉 DisplayLink 与发射器，便于切换方案时立刻销毁
    func tearDown() {
        stopDrift()
        emitters.forEach { $0.removeFromSuperlayer() }
        emitters.removeAll()
        didBootstrap = false
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startDrift()
        } else {
            stopDrift()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 1, bounds.height > 1 else { return }
        if emitters.isEmpty {
            buildEmitters()
        }
        updateEmitterGeometry(at: CACurrentMediaTime() - startTime)
        // 假装已运行一段时间，首帧就铺满，避免从空慢慢冒出来
        if !didBootstrap {
            didBootstrap = true
            let past = CFTimeInterval(particleLifetime)
            for emitter in emitters {
                emitter.beginTime = CACurrentMediaTime() - past
            }
        }
    }

    // MARK: - Build

    private func buildEmitters() {
        emitters.forEach { $0.removeFromSuperlayer() }
        emitters.removeAll()
        didBootstrap = false

        let birthRate = birthRatePerColor

        for cluster in clusters {
            let emitter = CAEmitterLayer()
            emitter.emitterShape = .circle
            emitter.emitterMode = .volume
            // 不用 additive，避免叠成刺眼白心大光球
            emitter.renderMode = .oldestLast
            emitter.masksToBounds = false

            let cell = CAEmitterCell()
            cell.contents = flareImage
            cell.birthRate = birthRate
            cell.lifetime = particleLifetime
            cell.lifetimeRange = 0.6
            cell.velocity = 6
            cell.velocityRange = 5
            cell.emissionRange = .pi * 2
            // 中等尺寸：能重叠铺色，又不至于几个巨球
            cell.scale = 1.35
            cell.scaleRange = 0.35
            cell.scaleSpeed = -0.06
            cell.alphaSpeed = -0.18
            cell.color = cluster.color.withAlphaComponent(0.55).cgColor

            emitter.emitterCells = [cell]
            layer.addSublayer(emitter)
            emitters.append(emitter)
        }
    }

    private func updateEmitterGeometry(at time: CFTimeInterval) {
        let size = bounds.size
        let t = CGFloat(time) * speed
        // 发射区覆盖本格并与邻居重叠
        let radius = min(size.width, size.height) * 0.36

        for (index, cluster) in clusters.enumerated() {
            guard index < emitters.count else { break }
            let emitter = emitters[index]
            let phase = t * cluster.frequency + cluster.phase
            let nx = cluster.base.x
                + cluster.amplitude.width * sin(phase)
                + cluster.amplitude.width * 0.3 * cos(phase * 1.5)
            let ny = cluster.base.y
                + cluster.amplitude.height * cos(phase * 1.1)
                + cluster.amplitude.height * 0.25 * sin(phase * 1.3)

            emitter.emitterPosition = CGPoint(
                x: min(0.9, max(0.1, nx)) * size.width,
                y: min(0.9, max(0.1, ny)) * size.height
            )
            emitter.emitterSize = CGSize(width: radius, height: radius)
        }
    }

    // MARK: - Drift

    private func startDrift() {
        stopDrift()
        startTime = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func stopDrift() {
        displayLink?.invalidate()
        displayLink = nil
    }

    private func restartDriftIfNeeded() {
        if window != nil { startDrift() }
    }

    @objc private func tick(_ link: CADisplayLink) {
        updateEmitterGeometry(at: link.timestamp - startTime)
    }

    // MARK: - Flare image

    /// 动态生成一张模糊的圆形光斑图片，免去引入外部图片的麻烦
    private func createFlareImage() -> UIImage? {
        let size = CGSize(width: 60, height: 60)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }

        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let colors = [UIColor.white.cgColor, UIColor.white.withAlphaComponent(0.0).cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]

        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: locations) {
            context.drawRadialGradient(
                gradient,
                startCenter: center,
                startRadius: 0,
                endCenter: center,
                endRadius: size.width / 2,
                options: []
            )
        }

        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}

import SwiftUI

// MARK: - Public API

/// 彩色液体流动背景，效果接近视频中的多色 Mesh 渐变。
/// - iOS 18+：使用 `MeshGradient` 动画控制点
/// - iOS 15-17：使用多层高斯模糊色块叠加
/// - `flowAmplitude`：流动幅度，1.0 为基准，2.0+ 为大幅明显流动
public struct LiquidFlowBackground: View {
    private let speed: Double
    private let flowAmplitude: Double
    private let blurRadius: CGFloat
    private let cornerRadius: CGFloat

    public init(
        speed: Double = 1.0,
        flowAmplitude: Double = 1.0,
        blurRadius: CGFloat = 0,
        cornerRadius: CGFloat = 0
    ) {
        self.speed = speed
        self.flowAmplitude = flowAmplitude
        self.blurRadius = blurRadius
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        Group {
            if #available(iOS 18.0, *) {
                LiquidMeshFlowBackground(speed: speed, flowAmplitude: flowAmplitude)
            } else {
                LiquidBlobFlowBackground(speed: speed, flowAmplitude: flowAmplitude)
            }
        }
        .blur(radius: blurRadius)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

// MARK: - iOS 18+ Mesh Gradient

@available(iOS 18.0, *)
private struct LiquidMeshFlowBackground: View {
    let speed: Double
    let flowAmplitude: Double

    private let gridWidth = 4
    private let gridHeight = 4

    /// 按方位聚色：上暖、右黄、下蓝青、左紫粉，保证同色不对角离散
    private let baseColors: [(r: Double, g: Double, b: Double)] = [
        (1.00, 0.28, 0.22), // 红
        (1.00, 0.55, 0.12), // 橙
        (1.00, 0.82, 0.10), // 黄橙
        (1.00, 0.92, 0.18), // 黄

        (0.95, 0.20, 0.55), // 玫红
        (1.00, 0.40, 0.25), // 珊瑚
        (1.00, 0.78, 0.15), // 金黄
        (0.45, 0.95, 0.35), // 黄绿

        (0.55, 0.18, 0.95), // 紫
        (0.35, 0.45, 1.00), // 蓝紫
        (0.12, 0.75, 0.95), // 青
        (0.15, 0.95, 0.55), // 青绿

        (0.75, 0.15, 0.85), // 洋红
        (0.25, 0.25, 0.95), // 深蓝
        (0.10, 0.85, 0.90), // 湖蓝
        (0.20, 0.95, 0.45), // 绿
    ]

    private var basePoints: [SIMD2<Float>] {
        var points: [SIMD2<Float>] = []
        for row in 0..<gridHeight {
            for col in 0..<gridWidth {
                let x = Float(col) / Float(gridWidth - 1)
                let y = Float(row) / Float(gridHeight - 1)
                points.append(.init(x, y))
            }
        }
        return points
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { context in
            let time = context.date.timeIntervalSinceReferenceDate * speed
            MeshGradient(
                width: gridWidth,
                height: gridHeight,
                points: animatedPoints(at: time),
                colors: animatedColors(at: time)
            )
        }
        .ignoresSafeArea()
    }

    private func animatedPoints(at time: TimeInterval) -> [SIMD2<Float>] {
        // 大幅可见，但控制在网格不易折叠的范围（2.4 → ~1.7）
        let amp = Float(1.0 + (flowAmplitude - 1.0) * 0.50)
        let t = Float(time)

        return basePoints.enumerated().map { index, base in
            let sx = base.x * 2.2
            let sy = base.y * 2.0
            let local = Float(index) * 0.12

            var dx =
                (0.11 * sin(t * 0.48 + sx + sy * 0.35) +
                 0.07 * sin(t * 0.88 + sx * 1.3 + local) +
                 0.04 * cos(t * 1.25 + sy * 1.0) +
                 0.03 * sin(t * 0.22 + sx * 0.5 + sy)) * amp

            var dy =
                (0.11 * cos(t * 0.52 + sy + sx * 0.3) +
                 0.07 * cos(t * 0.92 + sy * 1.25 + local) +
                 0.04 * sin(t * 1.20 + sx * 1.0) +
                 0.03 * cos(t * 0.26 + sy * 0.6 + sx)) * amp

            // 四角钉死；四边只允许切向滑动，禁止往内收（避免黑边「咬」进色块）
            let onLeft = base.x <= 0.001
            let onRight = base.x >= 0.999
            let onTop = base.y <= 0.001
            let onBottom = base.y >= 0.999

            if (onLeft || onRight) && (onTop || onBottom) {
                dx = 0
                dy = 0
            } else if onLeft || onRight {
                dx = 0
                dy *= 0.55
            } else if onTop || onBottom {
                dy = 0
                dx *= 0.55
            }

            return SIMD2(
                clamp(base.x + dx, min: 0.02, max: 0.98),
                clamp(base.y + dy, min: 0.02, max: 0.98)
            )
        }
    }

    /// 各色域亮度脉动：某一时刻某色更“满”，但色相仍留在原网格领地
    private func animatedColors(at time: TimeInterval) -> [Color] {
        baseColors.enumerated().map { index, c in
            let phase = Double(index) * 0.7
            let pulse = 0.72 + 0.28 * sin(time * 0.65 + phase)
            return Color(
                red: min(1, c.r * pulse),
                green: min(1, c.g * pulse),
                blue: min(1, c.b * pulse)
            )
        }
    }

    private func clamp(_ value: Float, min: Float, max: Float) -> Float {
        Swift.max(min, Swift.min(max, value))
    }
}

// MARK: - iOS 15-17 Fallback (Blurred Blobs)

private struct LiquidBlobFlowBackground: View {
    let speed: Double
    let flowAmplitude: Double

    private struct Blob {
        let color: Color
        let base: CGPoint      // 0~1
        let amplitude: CGSize  // 位移幅度
        let frequency: Double  // 运动频率
        let phase: Double
        let size: CGFloat      // 相对容器宽度比例
    }

    private let blobs: [Blob] = [
        .init(color: .init(red: 1.0, green: 0.45, blue: 0.10), base: .init(x: 0.78, y: 0.18), amplitude: .init(width: 0.18, height: 0.14), frequency: 0.42, phase: 0.2, size: 0.95),
        .init(color: .init(red: 1.0, green: 0.82, blue: 0.12), base: .init(x: 0.62, y: 0.28), amplitude: .init(width: 0.16, height: 0.12), frequency: 0.55, phase: 1.1, size: 0.85),
        .init(color: .init(red: 1.0, green: 0.22, blue: 0.30), base: .init(x: 0.88, y: 0.42), amplitude: .init(width: 0.12, height: 0.16), frequency: 0.48, phase: 2.0, size: 0.75),
        .init(color: .init(red: 0.55, green: 0.18, blue: 0.95), base: .init(x: 0.22, y: 0.48), amplitude: .init(width: 0.20, height: 0.15), frequency: 0.38, phase: 0.8, size: 1.05),
        .init(color: .init(red: 0.10, green: 0.78, blue: 1.00), base: .init(x: 0.48, y: 0.58), amplitude: .init(width: 0.17, height: 0.18), frequency: 0.44, phase: 1.7, size: 0.90),
        .init(color: .init(red: 0.18, green: 0.92, blue: 0.55), base: .init(x: 0.35, y: 0.78), amplitude: .init(width: 0.15, height: 0.14), frequency: 0.52, phase: 2.6, size: 0.88),
        .init(color: .init(red: 0.12, green: 0.70, blue: 0.95), base: .init(x: 0.68, y: 0.72), amplitude: .init(width: 0.14, height: 0.16), frequency: 0.47, phase: 3.2, size: 0.82),
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { context in
            GeometryReader { proxy in
                let t = context.date.timeIntervalSinceReferenceDate * speed
                let size = proxy.size

                ZStack {
                    Color.black

                    ForEach(Array(blobs.enumerated()), id: \.offset) { _, blob in
                        let center = animatedCenter(for: blob, time: t, in: size)
                        let diameter = blob.size * max(size.width, size.height)

                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [blob.color.opacity(0.95), blob.color.opacity(0.0)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: diameter * 0.55
                                )
                            )
                            .frame(width: diameter, height: diameter)
                            .position(center)
                            .blur(radius: diameter * 0.28)
                            .blendMode(.screen)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }

    private func animatedCenter(for blob: Blob, time: TimeInterval, in size: CGSize) -> CGPoint {
        let amp = flowAmplitude
        let t = time * blob.frequency + blob.phase
        let x = blob.base.x
            + blob.amplitude.width * amp * sin(t)
            + blob.amplitude.width * amp * 0.35 * cos(t * 1.7)
        let y = blob.base.y
            + blob.amplitude.height * amp * cos(t * 1.15)
            + blob.amplitude.height * amp * 0.30 * sin(t * 1.35)
        return CGPoint(
            x: min(1.05, max(-0.05, x)) * size.width,
            y: min(1.05, max(-0.05, y)) * size.height
        )
    }
}

// MARK: - UIKit Bridge

#if canImport(UIKit)
import UIKit

public final class LiquidFlowBackgroundView: UIView {
    private let hostingController: UIHostingController<LiquidFlowBackground>

    public var speed: Double = 1.0 {
        didSet { hostingController.rootView = makeRootView() }
    }

    /// 流动幅度，建议大幅效果用 2.0 ~ 2.8
    public var flowAmplitude: Double = 1.0 {
        didSet { hostingController.rootView = makeRootView() }
    }

    public var blurRadius: CGFloat = 0 {
        didSet { hostingController.rootView = makeRootView() }
    }

    public var cornerRadius: CGFloat = 0 {
        didSet {
            layer.cornerRadius = cornerRadius
            layer.cornerCurve = .continuous
            layer.masksToBounds = true
            hostingController.rootView = makeRootView()
        }
    }

    public override init(frame: CGRect) {
        hostingController = UIHostingController(rootView: LiquidFlowBackground())
        super.init(frame: frame)
        commonInit()
    }

    public required init?(coder: NSCoder) {
        hostingController = UIHostingController(rootView: LiquidFlowBackground())
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .clear
        hostingController.view.backgroundColor = .clear
        addSubview(hostingController.view)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        hostingController.view.frame = bounds
    }

    private func makeRootView() -> LiquidFlowBackground {
        LiquidFlowBackground(
            speed: speed,
            flowAmplitude: flowAmplitude,
            blurRadius: blurRadius,
            cornerRadius: cornerRadius
        )
    }
}
#endif

// MARK: - Preview / Demo

#if DEBUG
struct LiquidFlowBackground_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            LiquidFlowBackground(speed: 1.0, cornerRadius: 44)
                .padding(24)

            // 模拟视频中的深色卡片容器
            RoundedRectangle(cornerRadius: 44, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                .padding(24)
        }
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}
#endif

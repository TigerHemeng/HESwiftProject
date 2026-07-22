//
//  LiquidMetalAuraView.swift
//  HESwiftProject
//
//  Created by mac on 2026/7/21.
//  Copyright © 2026 hemeng. All rights reserved.
//

import UIKit
import MetalKit
import simd

// MARK: - 调参速查（不懂 Metal 也可先改这些）
/*
 ┌──────────────┬──────────────────────────────┬───────────┬─────────────────────────┐
 │ 想改什么       │ 改哪里                         │ 当前参考值 │ 怎么调                   │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 整体快慢       │ 本文件 `speed`                 │ 1.75      │ 越大越快，建议 1.2~2.5    │
 │              │ 或外部 `metal.speed = …`        │           │ （页面里 HELiquid… 也有设）│
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 亮度           │ LiquidAura.metal 末尾          │ 1.35      │ `color * 1.35` 加大更亮  │
 │              │ `color * 1.35`                 │           │ 建议 1.2~1.5            │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 饱和度         │ LiquidAura.metal 末尾          │ 1.58      │ mix(..., 1.58) 加大更艳 │
 │              │ mix(灰度, color, 1.58)          │           │ 1.0=原色，>1 更饱和       │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 颜色本身       │ LiquidAura.metal `colors[8]`   │ RGB 0~1   │ 直接改各色核 RGB         │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 流动幅度       │ LiquidAura.metal `amps[8]`     │ ~0.2      │ 越大色块挪得越远         │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 色核移动快慢    │ LiquidAura.metal `freqs[8]`    │ ~0.8      │ 与 speed 相乘，越大越快  │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 液体搅动感     │ LiquidAura.metal 域扭曲         │ 0.12/0.04 │ warp 系数加大更「搅」    │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 弧顶高低       │ LiquidAura.metal `domeMask`    │ ry≈1.26   │ radius.y 加大弧更高     │
 │              │ center.y / radius.y            │           │ center.y 下移弧更鼓     │
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 弧呼吸幅度     │ domeMask 里 sin 前的系数        │ 0.015~0.035│ 加大晃动更明显；过大易破形│
 ├──────────────┼──────────────────────────────┼───────────┼─────────────────────────┤
 │ 发灰/发闷      │ softWeight 里 2.4；底色权重 0.45 │ —         │ 2.4↑更实；0.45↓色核更艳 │
 └──────────────┴──────────────────────────────┴───────────┴─────────────────────────┘

 文件分工：
 - 本文件：创建 MTKView、每帧把 time/speed 传给 GPU，几乎不决定「长什么样」
 - LiquidAura.metal：真正画颜色/弧形/流动，视觉调参主要改那个文件
 */

/// 用 Metal 全屏画「彩色液体光晕」的 UIView。
///
/// 原理简述（给非 Metal 同学）：
/// 1. `MTKView` 每秒约 60 次回调 `draw`
/// 2. 每次把「已运行时间 + 速度 + 分辨率」写入一块小内存（Uniforms）交给 GPU
/// 3. GPU 对每个像素跑 `liquidAuraFragment`（在 LiquidAura.metal），算出颜色和透明度
/// 4. 透明像素混到黑底上，就出现弧顶光晕
final class LiquidMetalAuraView: UIView {

    /// 整体动画速度倍率（传给 shader 的 `uniforms.speed`）。
    /// - 页面侧也可：`metal.speed = 1.75`
    /// - 越大流动越快；只想改快慢优先改这个，不必动 metal 文件
    var speed: Float = 1.4 {
        didSet { renderer?.speed = speed }
    }

    private var metalView: MTKView?
    private var renderer: LiquidAuraRenderer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        // 透明底：弧外区域要透出页面黑色，不能用不透明黑底
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        clipsToBounds = true
        setupMetal()
    }

    deinit {
        tearDown()
    }

    /// 从页面移除 / 切换方案时调用：停掉渲染并释放 Metal 对象，避免后台空跑。
    func tearDown() {
        metalView?.isPaused = true
        metalView?.delegate = nil
        renderer = nil
        metalView?.removeFromSuperview()
        metalView = nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        metalView?.frame = bounds
    }

    private func setupMetal() {
        // MTLDevice：本机 GPU。模拟器/极少数设备可能为 nil
        guard let device = MTLCreateSystemDefaultDevice() else {
            debugPrint("LiquidMetalAuraView: Metal unavailable")
            return
        }

        let mtkView = MTKView(frame: bounds, device: device)
        mtkView.framebufferOnly = true          // 只用于显示，省带宽
        mtkView.isPaused = false                // false = 连续刷新（动画需要）
        mtkView.enableSetNeedsDisplay = false
        mtkView.preferredFramesPerSecond = 60   // 想省电可降到 30
        mtkView.isOpaque = false
        // clear alpha=0：每帧先清成全透明，再画有颜色的弧
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if let metalLayer = mtkView.layer as? CAMetalLayer {
            metalLayer.isOpaque = false
        }
        addSubview(mtkView)
        metalView = mtkView

        let auraRenderer = LiquidAuraRenderer(device: device, metalView: mtkView)
        auraRenderer.speed = speed
        mtkView.delegate = auraRenderer
        renderer = auraRenderer
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // 离开窗口暂停，回到窗口继续，避免切走页面还在渲染
        metalView?.isPaused = (window == nil)
        if window != nil, metalView == nil {
            setupMetal()
        }
        renderer?.speed = speed
    }
}

// MARK: - Renderer（CPU 侧：组管线 + 每帧喂参数）

/// 负责：编译/绑定 shader、每帧更新 Uniforms、提交一次全屏三角形绘制。
/// 视觉效果参数几乎都在 LiquidAura.metal，这里主要是「开车」。
private final class LiquidAuraRenderer: NSObject, MTKViewDelegate {

    /// 与 LiquidAura.metal 里 `AuraUniforms` 内存布局必须一致（顺序、类型都要对齐）
    struct Uniforms {
        var time: Float           // 秒，从创建渲染器起算
        var speed: Float          // 速度倍率，shader 里 t = time * speed
        var resolution: SIMD2<Float> // 可绘制区域像素宽高（算宽高比用）
    }

    /// 与 `LiquidMetalAuraView.speed` 同步
    var speed: Float = 1.4

    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    /// 渲染管线：指定用哪个 vertex/fragment 函数、像素格式、如何混合透明
    private var pipelineState: MTLRenderPipelineState?
    /// CPU↔GPU 共享的小缓冲，每帧写入最新 Uniforms
    private var uniformBuffer: MTLBuffer?
    private var startTime: CFTimeInterval = CACurrentMediaTime()

    init(device: MTLDevice, metalView: MTKView) {
        self.device = device
        self.commandQueue = device.makeCommandQueue()!
        super.init()
        buildPipeline(pixelFormat: metalView.colorPixelFormat)
        uniformBuffer = device.makeBuffer(length: MemoryLayout<Uniforms>.stride, options: .storageModeShared)
        startTime = CACurrentMediaTime()
    }

    private func buildPipeline(pixelFormat: MTLPixelFormat) {
        // makeDefaultLibrary：加载 App 里编译进去的所有 .metal（含 LiquidAura.metal）
        // 函数名必须与 .metal 里 vertex/fragment 函数名完全一致
        guard let library = device.makeDefaultLibrary(),
              let vertex = library.makeFunction(name: "liquidAuraVertex"),
              let fragment = library.makeFunction(name: "liquidAuraFragment") else {
            debugPrint("LiquidAuraRenderer: shader functions missing（检查 LiquidAura.metal 是否加入 Target）")
            return
        }

        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction = vertex
        desc.fragmentFunction = fragment
        desc.colorAttachments[0].pixelFormat = pixelFormat

        // Alpha 混合：shader 返回的 mask 作为透明度，弧外为透明
        let attachment = desc.colorAttachments[0]!
        attachment.isBlendingEnabled = true
        attachment.rgbBlendOperation = .add
        attachment.alphaBlendOperation = .add
        attachment.sourceRGBBlendFactor = .sourceAlpha
        attachment.destinationRGBBlendFactor = .oneMinusSourceAlpha
        attachment.sourceAlphaBlendFactor = .one
        attachment.destinationAlphaBlendFactor = .oneMinusSourceAlpha

        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: desc)
        } catch {
            debugPrint("LiquidAuraRenderer pipeline error: \(error)")
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    /// 每帧调用：更新时间 → 编码一次全屏三角形 → 显示
    func draw(in view: MTKView) {
        guard let pipelineState,
              let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor),
              let uniformBuffer else {
            return
        }

        let time = Float(CACurrentMediaTime() - startTime)
        var uniforms = Uniforms(
            time: time,
            speed: speed,
            resolution: SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height))
        )
        memcpy(uniformBuffer.contents(), &uniforms, MemoryLayout<Uniforms>.stride)

        encoder.setRenderPipelineState(pipelineState)
        // fragment buffer(0) 对应 metal 里 [[buffer(0)]] 的 AuraUniforms
        encoder.setFragmentBuffer(uniformBuffer, offset: 0, index: 0)
        // 3 个顶点组成覆盖全屏的大三角形（见 liquidAuraVertex）
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

//
//  MetalController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/10/11.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit
import MetalKit
import simd
import Metal

// https://www.libsyk.com/Metal%E5%BC%80%E5%8F%91%E6%95%99%E7%A8%8B%E4%B8%80.html
// https://github.com/zhangfangtaozft/Metal-Tutorial?tab=readme-ov-file

class MetalController: HEViewController {
    var mtkView: MTKView!
    var render: LJLearnRender?
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if render == nil {
            let device = MTLCreateSystemDefaultDevice()
            self.mtkView = MTKView(frame: CGRect(x: 0, y: 0, width: 200, height: 200), device: device)
            mtkView.framebufferOnly = true// 一个布尔值，确定可绘制对象的纹理是否仅用于渲染。
            self.view.addSubview(mtkView)
            
            render = LJLearnRender(mtkView: mtkView, superView: self.view)
            mtkView.delegate = render
            mtkView.draw()
        }
    }
}


class LJLearnRender: NSObject, MTKViewDelegate {
    // 属性声明
    var pipelineState: MTLRenderPipelineState?
    var commandQueue: MTLCommandQueue?
    weak var device: MTLDevice?
    var viewportSize = vector_uint2(0, 0)
    var indexBuffer: MTLBuffer?
    var indexCount: Int = 0
    var vertices: MTLBuffer?
    weak var mtkView: MTKView?
    weak var superView: UIView?

    // 初始化方法
    init(mtkView: MTKView, superView: UIView) {
        super.init()
        self.device = mtkView.device
        self.mtkView = mtkView
        self.superView = superView
        self.viewportSize = vector_uint2(UInt32(mtkView.drawableSize.width), UInt32(mtkView.drawableSize.height))
        setupCommandQueue()
        setUpPipeline(mtkView: mtkView)
        initConfig()
        
        
    }

    // 初始化配置
    private func initConfig() {
        setupVertex()
    }

    // 初始化命令队列
    private func setupCommandQueue() {
        guard let device = device else { return }
        commandQueue = device.makeCommandQueue()
    }

    // 初始化管道状态
    private func setUpPipeline(mtkView: MTKView) {
        guard let device = device else { return }
        
        // MTL渲染管线描述符
        let defaultLibrary = device.makeDefaultLibrary()
        let vertexFunction = defaultLibrary?.makeFunction(name: "vertexLearnShader")
        let fragmentFunction = defaultLibrary?.makeFunction(name: "fragmentLearnShader")
        
        let pipelineStateDescriptor = MTLRenderPipelineDescriptor()
        
        // 设置管道调用的顶点和片段函数
        pipelineStateDescriptor.vertexFunction = vertexFunction
        pipelineStateDescriptor.fragmentFunction = fragmentFunction
        pipelineStateDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        
        // 创建管道状态
        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineStateDescriptor)
        } catch {
            print("Failed to create pipeline state: \(error)")
        }
    }

    // 初始化顶点数据
    // 只看x/y轴的话，画布中心点是(0,0)，左上角(-1,1)，左下角(-1,-1)，右上角(1,1)，右下角(1,-1)
    private func setupVertex() {
        let quadVertices: [vector_float4] = [
            vector_float4(0.0, 0.5, 0.0, 1.0),       // 顶点 0
            vector_float4(-0.5, -0.5, 0.0, 1.0),    // 左下 1
            vector_float4(0.5, -0.5, 0.0, 1.0)      // 右下 2
        ]
        
        guard let device = device else { return }
        vertices = device.makeBuffer(bytes: quadVertices,
            length: MemoryLayout<vector_float4>.size * quadVertices.count,
            options: .storageModeShared)
    }

    // MARK: MTKViewDelegate
    // MTKView的大小改变
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        viewportSize = vector_uint2(UInt32(size.width), UInt32(size.height))
    }

    // 向着色器传递数据
    func draw(in view: MTKView) {
        guard let commandBuffer = commandQueue?.makeCommandBuffer(),
              let renderPassDescriptor = view.currentRenderPassDescriptor else {
            //commandBuffer?.commit()
            return
        }
        
        // 设置背景色
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColorMake(0.5, 0.5, 0.5, 1)
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        
        // 创建渲染命令编码器
        guard let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }
        
        // 设置视口
        renderCommandEncoder.setViewport(MTLViewport(originX: 0, originY: 0, width: Double(viewportSize.x), height: Double(viewportSize.y), znear: -1, zfar: 1))
        
        // 设置渲染管线状态
        if let pipelineState = pipelineState {
            renderCommandEncoder.setRenderPipelineState(pipelineState)
        }
        
        // 设置顶点缓冲区
        if let vertices = vertices {
            renderCommandEncoder.setVertexBuffer(vertices, offset: 0, index: 0)
        }
        
        // 绘制三角形
        renderCommandEncoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 3)
        
        // 标记编码结束
        renderCommandEncoder.endEncoding()
        
        // 呈现 drawable
        commandBuffer.present(view.currentDrawable!)
        commandBuffer.commit()
    }
}

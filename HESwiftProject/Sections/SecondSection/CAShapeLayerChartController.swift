//
//  CAShapeLayerChartController.swift.swift
//  HESwiftProject
//
//  Created by HeMeng on 2026/7/17.
//  Copyright © 2026 hemeng. All rights reserved.
//

import Foundation

class CAShapeLayerChartController: HEViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        /*
         在CADisplayLink 回调中可以实时获取strokeEnd或其他属性，通过layer.presentation().strokeEnd可以在动画过程中实时获取。presentation() 是 iOS 提供的唯一能读取动画中间状态的官方 API
         注意：你不能通过 KVO（观察）来监听 presentationLayer，因为它是瞬时的、不断变化的拷贝。
         */
        
        
        let chartView = HEShapeLayerChartView()
        chartView.values = [11, 22, 33, 44, 55, 44, 22, 11, 0]
        
        let dualChartView = HEShapeLayerChartView()
        dualChartView.values = [11, 33, 3, -4, -55, -10, 22, 11, 0]
        
        let sparklineView = HEShapeLayerSparklineView()
        sparklineView.values = [11, 22, 33, 44, 55, 44, 22, 11, 0]
        sparklineView.highlightStartIndex = 3
        sparklineView.highlightEndIndex = 4
        
        let gaugeView = HEShapeLayerGaugeView()
        gaugeView.progress = 0.3
        
        let glowCurveView  = HEShapeLayerGlowCurveView()
        glowCurveView.progress = 0.8
        
        self.view.addSubview(chartView)
        self.view.addSubview(dualChartView)
        self.view.addSubview(sparklineView)
        self.view.addSubview(gaugeView)
        self.view.addSubview(glowCurveView)
        
        let viewColor =  HEColor(hexStr: "1F222A")
        chartView.backgroundColor = viewColor
        dualChartView.backgroundColor = viewColor
        sparklineView.backgroundColor = viewColor
        gaugeView.backgroundColor = viewColor
        glowCurveView.backgroundColor = viewColor
        self.view.backgroundColor = HEColor(hexStr: "#0F1115")
        
        let viewWidth = (kScreenWidth - 80) / 2
        let viewHeight = viewWidth * 0.8
        chartView.frame = CGRect(x: 20, y: 20, width: viewWidth, height: viewHeight)
        dualChartView.frame = CGRect(x: chartView.frame.maxX + 40, y: chartView.frame.minY, width: viewWidth, height: viewHeight)
        sparklineView.frame = CGRect(x: 20, y: chartView.frame.maxY + 20, width: viewWidth, height: viewHeight)
        gaugeView.frame = CGRect(x: sparklineView.frame.maxX + 40, y: sparklineView.frame.minY, width: viewWidth, height: viewHeight)
        glowCurveView.frame = CGRect(x: 20, y: sparklineView.frame.maxY + 20, width: viewWidth, height: viewHeight)
        
        self.testFunc(gaugeView: gaugeView)
        
        /*
         让“圆点”与“绘制进度”同步
         利用 Mask（推荐）：
         将曲线图层复制一份作为圆点的父容器。
         直接用 CAKeyframeAnimation设置path 移动圆点，让圆点的动画时长和曲线的 strokeEnd 动画时长完全一致（使用相同的 duration 和 beginTime），视觉上就是圆点领着线条走。
         */
    }
    
    private func testFunc(gaugeView: HEShapeLayerGaugeView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
//            gaugeView.progress = 0.6
//            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
//                gaugeView.progress = 0.8
//                
//            }
            
            
//            let animation = CABasicAnimation(keyPath: "strokeEnd")
//            animation.fromValue = 0.3   // 起始值
//            animation.toValue = 0.9
//            animation.duration = 5
//            // 保持最终状态（动画结束后不反弹）
//            animation.fillMode = .forwards
//            animation.isRemovedOnCompletion = false
//            gaugeView.progressMaskLayer.add(animation, forKey: "strokeEnd")
            
            
//            CATransaction.begin()
//            CATransaction.setAnimationDuration(5)
//            CATransaction.setCompletionBlock {
//                // 动画完成
//                
//            }
//            gaugeView.progressMaskLayer.strokeEnd = 0.9
//            CATransaction.commit()
        }
        
    }
    
    // MARK: - 获取贝塞尔曲线上某个进度点的位置
    // 针对三次贝塞尔曲线（addCurve）的数学公式：
    // 对于起点 P0、终点 P3、控制点 P1、P2，在进度 t（0~1）时的坐标公式如下：
    func pointOnCubicBezier(t: CGFloat,
                            p0: CGPoint, p1: CGPoint,
                            p2: CGPoint, p3: CGPoint) -> CGPoint {
        let t1 = 1 - t
        let x = pow(t1, 3) * p0.x + 3 * pow(t1, 2) * t * p1.x + 3 * t1 * pow(t, 2) * p2.x + pow(t, 3) * p3.x
        let y = pow(t1, 3) * p0.y + 3 * pow(t1, 2) * t * p1.y + 3 * t1 * pow(t, 2) * p2.y + pow(t, 3) * p3.y
        return CGPoint(x: x, y: y)
    }
    
    // 如果是二次贝塞尔（addQuadCurve），公式更简单：
    func pointOnQuadBezier(t: CGFloat,
                           p0: CGPoint, p1: CGPoint, p2: CGPoint) -> CGPoint {
        let t1 = 1 - t
        let x = pow(t1, 2) * p0.x + 2 * t1 * t * p1.x + pow(t, 2) * p2.x
        let y = pow(t1, 2) * p0.y + 2 * t1 * t * p1.y + pow(t, 2) * p2.y
        return CGPoint(x: x, y: y)
    }
}

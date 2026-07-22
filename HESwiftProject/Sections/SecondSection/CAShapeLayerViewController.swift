//
//  CAShapeLayerViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/4.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class CAShapeLayerViewController: HEViewController {
    /*
     https://juejin.cn/post/6995482699037147166#heading-6
     https://juejin.cn/post/6844903972168269837#heading-0
     
     CAShapeLayer属于CoreAnimation框架，通过GPU来渲染图形，节省性能，动画渲染直接提交给手机GPU，不消耗内存。 每个CAShapeLayer对象都代表着将要被渲染到屏幕上的一个任意的形状(shape)，具体的形状由其path(类型为CGPathRef)属性指定。 普通的CALayer是矩形，需要frame属性。CAShapeLayer初始化时也需要指定frame值，但它本身没有形状，它的形状来源于其属性path ，CAShapeLayer中shape需要形状才能生效。UIBezierPath可以为其提供绘制形状的path。
     
     CAShapeLayer属性
     lineWidth: 宽度以路径线为中心
     lineDashPhase: 开始绘制位置在虚线长度中的位置
     lineDashPattern: 虚线的规格，数组定义了实线和空格的宽度。虚线图案指定为NSNumber对象数组，这些对象分别指定虚线图案的已绘制线段和未绘制线段的长度。例如，传递一个值为[2,3]的数组会设置一个dash模式，该模式在2个用户空间的长绘制段和3个用户空间的长未绘制段之间交替。传递值[10,5,5,5]将模式设置为一个10单元的已绘制段、一个5单元的未绘制段、一个5单元的已绘制段和一个5单元的未绘制段。默认为nil，实线
     */
    
    /*
     CAGradientLayer & CAReplicatorLayer
     https://blog.csdn.net/guoyongming925/article/details/111591591
     */

    private let gradientProgressView = HEGradientProgressView(frame: CGRect(x: 10, y: 80, width: 200, height: 30))
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Dotted Line Border
        addDottedLineView()
        
        // Progress View
        addProgressLayer()
        
        self.view.addSubview(gradientProgressView)
        gradientProgressView.setProgress(0.5)
        
        self.view.layer.addSublayer(gradientLayer)
        gradientLayer.frame = CGRect(x: 50, y: 200, width: 200, height: 200)
        
        self.addSlider()
    }
    
    /*
     CAGradientLayerType.radial
     startPoint(x: 0.5, y: 0.5) endPoint(x: 1.0, y: 1.0) 以中心圆点向四周扩散的渐变效果
     startPoint(x: 0.0, y: 0.0) endPoint(x: 1.0, y: 1.0) 扇形扩散的渐变效果
     */
    private lazy var gradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer.init()
        gradientLayer.startPoint = CGPoint.init(x: 0.5, y: 0.5)
        gradientLayer.endPoint = CGPoint.init(x: 1.0, y: 1.0)
        gradientLayer.colors = [UIColor.green.withAlphaComponent(1.0).cgColor, /*UIColor.green.withAlphaComponent(0.8).cgColor,*/ UIColor.green.withAlphaComponent(0.0).cgColor]
        gradientLayer.locations = [0, 1.0]
        gradientLayer.type = CAGradientLayerType.radial
        return gradientLayer
    }()
    

    // MARK: - Dotted Line Border
    private func addDottedLineView() {
        let view = UIView(frame: CGRect(x: 10, y: 10, width: 80, height: 50))
        view.backgroundColor = .systemPink
        self.view.addSubview(view)
        addDottedLineBorder(view: view, lineColor: .systemBlue, lineWidth: 2, lineLength: 4, lineSpacing: 3)
    }
    
    private func addDottedLineBorder(view: UIView, lineColor: UIColor, lineWidth: CGFloat, lineLength: CGFloat, lineSpacing: CGFloat) {
        let shapeLayer = CAShapeLayer()
        shapeLayer.frame = view.bounds
        shapeLayer.path = UIBezierPath(rect: view.bounds).cgPath
        shapeLayer.fillColor = nil
        shapeLayer.strokeColor = lineColor.cgColor
        shapeLayer.lineWidth = lineWidth
        shapeLayer.lineCap = .round
        shapeLayer.lineDashPattern = [NSNumber(floatLiteral: lineLength), NSNumber(floatLiteral: lineSpacing)]
        view.layer.addSublayer(shapeLayer)
    }

    
    // MARK: - Progress View
    private var shapeLayer = CAShapeLayer()
    private func addProgressLayer() {
        let progressLineWidth: CGFloat = 6
        
        shapeLayer.frame = CGRect(x: 120, y: 10, width: 60, height: 60)
        shapeLayer.backgroundColor = UIColor.lightGray.withAlphaComponent(0.5).cgColor
        shapeLayer.lineCap = .round
        shapeLayer.fillColor = UIColor.systemPink.cgColor
        shapeLayer.strokeColor = UIColor.white.cgColor
        shapeLayer.strokeStart = 0.0
        shapeLayer.strokeEnd = 0.0
        shapeLayer.lineWidth = progressLineWidth
        
        // 计算圆心和半径
        let center = CGPoint(x: shapeLayer.frame.width/2, y: shapeLayer.frame.height/2)
        let radius = (min(shapeLayer.frame.width, shapeLayer.frame.height) - progressLineWidth) / 2
        // 创建路径
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -Double.pi/2, endAngle: -Double.pi/2 + Double.pi * 2.0, clockwise: true)
        shapeLayer.path = path.cgPath
        
        self.view.layer.addSublayer(shapeLayer)
        
        // 添加遮罩，实现渐变色
//        shapeLayer.backgroundColor = nil
//        shapeLayer.fillColor = UIColor.clear.cgColor
//        shapeLayer.strokeColor = UIColor.blue.cgColor
//        shapeLayer.strokeEnd = 0.5
//        let gradientLayer = CAGradientLayer.init()
//        gradientLayer.backgroundColor = UIColor.red.cgColor
//        gradientLayer.frame = shapeLayer.frame
//        gradientLayer.mask = shapeLayer
//        gradientLayer.colors = [UIColor.red.cgColor, UIColor.orange.cgColor]
//        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
//        gradientLayer.endPoint = CGPoint(x: 1, y: 0)
//        self.view.layer.addSublayer(gradientLayer)
        
        
        // 根据进度调用 或 用CABasicAnimation修改strokeEnd属性做动画
        setProgress(0.75)
    }
    
    private func setProgress(_ progress: CGFloat, animation: Bool = false) {
        // 禁用隐式动画
        CATransaction.begin()
        CATransaction.setDisableActions(!animation)
        shapeLayer.strokeEnd = progress
        CATransaction.commit()
    }
    
    // MARK: Add UISlider
    private func addSlider() {
        let slider = UISlider(frame: CGRect(x: 30, y: kScreenHeight - kNavBarHeight - 80, width: kScreenWidth - 60, height: 40))
        slider.addTarget(self, action: #selector(sliderValueChange(_ :)), for: .valueChanged)
        self.view.addSubview(slider)
    }
    
    @objc private func sliderValueChange(_ sender: UISlider) {
        setProgress(CGFloat(sender.value))
        gradientProgressView.setProgress(sender.value)
    }
}

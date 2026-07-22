//
//  CAAnimationViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/4.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class CAAnimationViewController: HEViewController {
    /*
     参考：https://juejin.cn/post/7037375741176053768
     
     keyPath常用的值
     transform.rotation.x  围绕x轴变化，0.0-1.0围绕x轴翻转
     transform.rotation.y  围绕y轴变化
     transform.rotation.z  围绕z轴变化
     transform.scale       缩放比例
     bounds                视图的大小变化，position是不变的
     position              视图中心点
     backgroundColor       背景颜色的变化
     opacity               透明度的变化
     contents              内容的变化
     
     
     CABasicAnimation 属性
     speed: 速度，如果为2，则时长会减半
     autoreverses：动画执行完后是否逆动画，一般都设置为NO
     fillMode：动画结束后的状态。Removed为原始状态。Forwards为最后状态，要配和removedOnCompletion为NO实现
     timingFunction：动画速度的变化，CAMediaTimingFunctionName.linear为匀速，EaseInOut为头尾慢，中间快，EaseIn为开始慢，接着加速，EaseOut就是开始加速，最后慢
     */
    
    /*
     通过事务提交动画监听属性动画完成
     CATransaction.begin()
     CATransaction.setCompletionBlock {
        // 动画完成
     }
     shapeLayer.add(animation, forKey: "strokeAnimation")
     CATransaction.commit()
     
     通过事务实现简单的属性动画效果
     CATransaction.begin()
     CATransaction.setAnimationDuration(5)
     CATransaction.setCompletionBlock {}
     gaugeView.progressMaskLayer.strokeEnd = 0.9
     CATransaction.commit()
     */
    
    private lazy var animationView: UIView = {
        let view = UIView()
        view.frame = CGRect(x: 100, y: 200, width: 60, height: 60)
        view.backgroundColor = .systemPink
        return view
    }()
    
    private lazy var lineView: UIView = {
        let radius = kScreenWidth/4
        let center = CGPoint(x: kScreenWidth/2, y: 400)
        let pointLineWidth = 10.0
        let pointLineHeight = 4.0
        let lineView = UIView()
        lineView.backgroundColor = .systemPink
        lineView.frame = CGRect(x: center.x - radius - pointLineWidth/2, y: center.y - pointLineHeight/2, width: pointLineWidth, height: pointLineHeight)
        return lineView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.addSubview(animationView)
        self.view.addSubview(lineView)
        
        let segmentedControl = UISegmentedControl.init(items: ["Simple", "Reverses", "Group", "ImgViewAni", "Path"])
        segmentedControl.frame = CGRect(x: 0, y: 20, width: self.view.bounds.width, height: 40)
        // 设置为true时按钮根据文案宽度等比撑满segmentedControl
        segmentedControl.apportionsSegmentWidthsByContent = true
        //segmentedControl.selectedSegmentIndex = 0
        // 选中的按钮背景色
        segmentedControl.selectedSegmentTintColor = .systemBlue
//        segmentedControl.setWidth(120, forSegmentAt: 0)
//        segmentedControl.setWidth(120, forSegmentAt: 1)
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        self.view.addSubview(segmentedControl)
    }
    
    @objc private func segmentedControlChanged(sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        if index == 0 {
            startSimpleBasicAnimation()
        } else if index == 1 {
            startAutoreversesPositionAnimation()
        } else if index == 2 {
            startGroupAnimation()
        } else if index == 3 {
            startImageViewAnimate()
        } else if index == 4 {
            //startPathAnimate()
            startPathWithRotateAutoAnimation()
        }
    }

    // MARK: 简单的属性动画
    private func startSimpleBasicAnimation() {
        animationView.layer.removeAllAnimations()
        
        let animation = CABasicAnimation.init(keyPath: "transform.rotation.z")
        animation.fromValue = 0.0
        animation.toValue = CGFloat(Double.pi*2)
        animation.duration = 2.0
        // autoreverses：动画执行完后是否逆动画，一般都设置为NO
        animation.autoreverses = false
        // fillMode：动画结束后的状态。Removed为原始状态。Forwards为最后状态，要配和removedOnCompletion为NO实现
        animation.fillMode = .forwards
        // removedOnCompletion：执行动画后要不要删除动画。设置为NO则切换后台或者控制器之间，动画不会消失
        animation.isRemovedOnCompletion = false
        // repeatCount：重复次数，MAXFLOAT则为重复进行
        animation.repeatCount = MAXFLOAT
        animationView.layer.add(animation, forKey: "rotationAnimation")
    }
    
    // MARK: 简单的循环动画
    // 动画开始和结束状态不一致，可通过设置autoreverses = true实现动画循环的效果
    private func startAutoreversesPositionAnimation() {
        animationView.layer.removeAllAnimations()
        
        let positionAnimation = CABasicAnimation.init(keyPath: "position")
        positionAnimation.fromValue = CGPoint(x: 130, y: 230)
        positionAnimation.toValue = CGPoint(x: 230, y: 430)
        positionAnimation.duration = 2.0
        
        // autoreverses：动画执行完后是否逆动画
        positionAnimation.autoreverses = true
        
        positionAnimation.fillMode = .forwards
        positionAnimation.isRemovedOnCompletion = false
        positionAnimation.repeatCount = MAXFLOAT
        animationView.layer.add(positionAnimation, forKey: "positionAnimation")
    }
    
    // MARK: 属性动画组
    private func startGroupAnimation() {
        animationView.layer.removeAllAnimations()
        
        let scaleAnimation = CAKeyframeAnimation.init(keyPath: "transform.scale")
        scaleAnimation.values = [1.0, 1.5, 1.0]
        scaleAnimation.keyTimes = [0, 0.5, 1.0]
        
        let opacityAnimation = CAKeyframeAnimation.init(keyPath: "opacity")
        opacityAnimation.values = [0.1, 1.0, 0.1]
        opacityAnimation.keyTimes = [0, 0.5, 1.0]
        
        let group = CAAnimationGroup()
        //group.timingFunction = CAMediaTimingFunction(controlPoints: 0.42, 0.00, 0.58, 1.00)
        group.duration = 2.0
        group.animations = [scaleAnimation, opacityAnimation]
        group.isRemovedOnCompletion = false
        group.fillMode = .forwards
        group.repeatCount = MAXFLOAT
        // *** 这里设置delegate是强引用，注意循环引用 ***
        //group.delegate = self
        self.animationView.layer.add(group, forKey: "groupAnimationKey")
    }
    
    // MARK: UIImageView属性帧动画，控制更加灵活
    private func startImageViewAnimate() {
        animationView.layer.removeAllAnimations()
        
        let images: [CGImage] = []
        let times: [NSNumber] = []
        let keyAnimation = CAKeyframeAnimation.init(keyPath: "contents")
        keyAnimation.values = images
        keyAnimation.keyTimes = times
        keyAnimation.duration = 3.0
        keyAnimation.repeatCount = MAXFLOAT
        keyAnimation.fillMode = .forwards
        //animationView.layer.add(keyAnimation, forKey: "KeyFrameAnimation")
    }
    
    private func startPathAnimate() {
        animationView.layer.removeAllAnimations()
        
        let bezierPath = UIBezierPath()
        bezierPath.move(to: CGPoint(x: 50, y: 200))
        bezierPath.addCurve(to: CGPoint(x: 300, y: 200), controlPoint1: CGPoint(x: 100, y: 50), controlPoint2: CGPoint(x: 250, y: 550))
        
        // 创建关键帧动画，让 position 跟随路径
        let animation = CAKeyframeAnimation(keyPath: "position")
        animation.path = bezierPath.cgPath
        animation.duration = 4.0
        // 关键！保证整条路径上速度均匀（拐弯处不变速）
        animation.calculationMode = .paced
        // 如果想圆点箭头指向切线方向可开启
        //animation.rotationMode = .rotateAuto
        
        animationView.layer.add(animation, forKey: "movePathKey")
    }
    
    private func startPathWithRotateAutoAnimation() {
        let radius = kScreenWidth/4
        let center = CGPoint(x: kScreenWidth/2, y: 400)
        let startAngle = CGFloat.pi
        let endAngle: CGFloat = 0
        //let clampedProgress = max(0, min(self.progress, 1))
        //let progressAngle = startAngle * (1 + clampedProgress)
        let bezierPath = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: true
        )
        
        // 创建关键帧动画，让 position 跟随路径
        let animation = CAKeyframeAnimation(keyPath: "position")
        animation.path = bezierPath.cgPath
        animation.duration = 5.0
        // 关键！保证整条路径上速度均匀（拐弯处不变速）
        animation.calculationMode = .paced
        // 如果想圆点箭头指向切线方向可开启，一定要测试开启和不开启的区别
        //animation.rotationMode = .rotateAuto
        
        lineView.layer.add(animation, forKey: "AnimationRotateAutoKey")
    }
}


extension CAAnimationViewController: CAAnimationDelegate {
    func animationDidStart(_ anim: CAAnimation) {
        
    }
    
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) {
        
    }
}

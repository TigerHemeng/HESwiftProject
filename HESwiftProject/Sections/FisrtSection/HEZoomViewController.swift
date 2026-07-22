//
//  HEZoomViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/3/11.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

///基于锚点的缩放动画
class HEZoomViewController: HEViewController {
    private var zoomView: UIView!
    private var touchButton: HETouchButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        touchButton = HETouchButton.init(frame: CGRect.init(x: kScreenWidth-AudioTouchButtonWH, y: 100, width: AudioTouchButtonWH, height: AudioTouchButtonWH), superViewSize: CGSize.init(width: kScreenWidth, height: kScreenHeight - kNavBarHeight), clickHandle: { [weak self] in
            guard let weakSelf = self else {
                return
            }
            weakSelf.audioTouchButtonZoom(isMin: false, zoomView: weakSelf.zoomView)
        })
        self.view.addSubview(touchButton)
        
        zoomView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: kScreenWidth, height: kScreenHeight - kNavBarHeight))
        zoomView.backgroundColor = .cyan
        self.view.addSubview(zoomView)
        zoomView.addGestureRecognizer(UITapGestureRecognizer.init(target: self, action: #selector(minView)))
    }
    
    @objc func minView() {
        audioTouchButtonZoom(isMin: true, zoomView: zoomView)
    }
    
    private lazy var isZooming = false
    private func audioTouchButtonZoom(isMin: Bool, zoomView: UIView) {
        guard isZooming == false else {//防止缩放过程中再次点击
            return
        }
        
        isZooming = true
        
        if !isMin {
            //放大之前touchButton可能移动过，所以要更新一下zoomView的frame保持和touchButton一致
            zoomView.frame = touchButton.frame
        }
        let zoomSuperViewWidth = kScreenWidth
        let zoomSuperViewHeight = kScreenHeight - kNavBarHeight
        
        //计算锚点
        let x: CGFloat = (touchButton.state == .leftTop || touchButton.state == .leftBottom) ? 0 : 1.0
        /*
         锚点的竖直方向的值不能直接基于touchButton.center.y计算，需要考虑到偏移问题。
         因为最小化时想要的效果是和touchuButton(悬浮窗)一样大小，如果直接基于touchButton.center.y算出来的效果会看到 touchButton在竖直方向的上半部分缩到最小时 zoomView.frame.origin.y < touchButton.frame.origin.y；同理 在下半部分缩到最小时zoomView.frame.origin.y > touchButton.frame.origin.y，放大时效果也会有异常
         */
        let pointOffset = (touchButton.frame.origin.y + touchButton.center.y/zoomSuperViewHeight*AudioTouchButtonWH) / zoomSuperViewHeight * AudioTouchButtonWH
        let y = (touchButton.frame.origin.y + pointOffset) / zoomSuperViewHeight
        setAnchorPoint(point: CGPoint.init(x: x, y: y), forView: zoomView)
        
        if isMin {
            UIView.animate(withDuration: 0.35) {
                zoomView.transform = CGAffineTransform.init(scaleX: AudioTouchButtonWH / zoomSuperViewWidth, y: AudioTouchButtonWH / zoomSuperViewHeight)
                zoomView.alpha = 0.5
            } completion: { (isFinished) in
                zoomView.isHidden = true
                self.isZooming = false
            }
        } else {
            zoomView.isHidden = false
            UIView.animate(withDuration: 0.35) {
                zoomView.transform = CGAffineTransform.init(scaleX: 1, y: 1)
                zoomView.alpha = 1.0
            } completion: { (isFinished) in
                self.isZooming = false
                //防止计算有误差，重置一下放大展示时的frame
                zoomView.frame = CGRect.init(x: 0, y: 0, width: zoomSuperViewWidth, height: zoomSuperViewHeight)
            }
        }
    }
    
    private func setAnchorPoint(point: CGPoint, forView view: UIView) {
        //如果更改了一个图层的AnchorPoint，那么这个图层会发送位移。
        //为啥会位移？因为position是根据frame及锚点计算出来的，锚点改变时position不变，所以frame的origin发生改变
        //position = CGPoint(frame.origin.x + frame.size.width*layer.anchorPoint.x, frame.origin.y + frame.size.height*layer.anchorPoint.y)
        let oldFrame = view.frame
        view.layer.anchorPoint = point
        debugPrint("view.layer.anchorPoint = \(view.layer.anchorPoint)")
        //修复frame
        view.frame = oldFrame
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}


let AudioTouchButtonWH: CGFloat = 72
///跟随手指移动的button，手指松开后水平方向根据就近原则移动到屏幕的一边
class HETouchButton: UIView {
    enum PositionState {
        case leftTop
        case leftBottom
        case rightTop
        case rightBottom
    }
    
    private(set) lazy var state: PositionState = .rightTop
    private var clickHandle: (() -> Void)?
    private var textLabel: UILabel!
    private let superViewSize: CGSize
    
    init(frame: CGRect? = nil, superViewSize: CGSize = CGSize.init(width: kScreenWidth, height: kScreenHeight), clickHandle: @escaping () -> Void) {
        self.superViewSize = superViewSize
        let frame = frame ?? CGRect.init(x: superViewSize.width - AudioTouchButtonWH, y: kNavBarHeight + 80, width: AudioTouchButtonWH, height: AudioTouchButtonWH)
        super.init(frame: frame)
        self.clickHandle = clickHandle
        self.backgroundColor = .red
        self.layer.mask = leftRoundMaskLayer
        
        let label = UILabel.init(frame: CGRect.init(origin: .zero, size: frame.size))
        label.text = "move"
        label.textColor = .white
        label.textAlignment = .center
        self.addSubview(label)
        
        let tapGes = UITapGestureRecognizer.init(target: self, action: #selector(goToAudioCallVC))
        self.addGestureRecognizer(tapGes)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func goToAudioCallVC() {
        var isAllowClick = false
        //这里不能直接用isMoving判断，因为点击时非常容易就触发isMoving=true，所以用水平方向的位置偏移来判断，偏移小于3才允许响应点击
        if abs(self.frame.origin.x - 0) <= 3 || abs(self.frame.origin.x - (superViewSize.width - AudioTouchButtonWH)) <= 3 {
            isAllowClick = true
        }
        if isAllowClick {
            clickHandle?()
        }
    }
    
    //MARK: - Touch
    private lazy var isMoving = false
    private lazy var beganPoint = CGPoint.zero
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else {
            return
        }
        beganPoint =  point
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let point = touches.first?.location(in: self) else {
            return
        }
        if !isMoving {
            self.layer.mask = movingMaskLayer
        }
        isMoving = true
        self.center.x += (point.x - beganPoint.x)
        self.center.y += (point.y - beganPoint.y)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        isMoving = false
        guard let point = touches.first?.location(in: self) else {
            return
        }
        moveEndAction(point: point)
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isMoving = false
        guard let point = touches.first?.location(in: self) else {
            return
        }
        moveEndAction(point: point)
    }
    
    private func moveEndAction(point: CGPoint) {
        let offsetX = point.x - beganPoint.x
        let offsetY = point.y - beganPoint.y
        var finalCenterX: CGFloat
        var finalCenterY: CGFloat
        if self.center.x + offsetX >= superViewSize.width / 2 {//移动到右边
            finalCenterX = superViewSize.width - self.frame.size.width / 2
            if self.center.y + offsetY <= superViewSize.height / 2 {
                state = .rightTop
            } else {
                state = .rightBottom
            }
        } else {//移动到左边
            finalCenterX = self.frame.size.width / 2
            if self.center.y + offsetY <= superViewSize.height / 2 {
                state = .leftTop
            } else {
                state = .leftBottom
            }
        }
        
        if self.center.y + offsetY < self.frame.size.height / 2 {//超出屏幕顶部
            finalCenterY = self.frame.size.height / 2
        } else if self.center.y + offsetY > superViewSize.height - self.frame.size.height / 2 {//超出屏幕底部
            finalCenterY = superViewSize.height - self.frame.size.height / 2
        } else {
            finalCenterY = self.center.y + offsetY
        }
        
        UIView.animate(withDuration: 0.3) {
            self.center.x = finalCenterX
            self.center.y = finalCenterY
        } completion: { (isFinished) in
            if self.state == .leftTop || self.state == .leftBottom {
                self.layer.mask = self.rightRoundMaskLayer
            } else {
                self.layer.mask = self.leftRoundMaskLayer
            }
        }
    }
    
    private lazy var leftRoundMaskLayer: CAShapeLayer = {
        let path = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners: [.topLeft, .bottomLeft], cornerRadii: CGSize.init(width: 12, height: 12))
        let maskLayer = CAShapeLayer.init()
        maskLayer.frame = self.bounds
        maskLayer.path = path.cgPath
        return maskLayer
    }()
    
    private lazy var rightRoundMaskLayer: CAShapeLayer = {
        let path = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners: [.topRight, .bottomRight], cornerRadii: CGSize.init(width: 12, height: 12))
        let maskLayer = CAShapeLayer.init()
        maskLayer.frame = self.bounds
        maskLayer.path = path.cgPath
        return maskLayer
    }()
    
    private lazy var movingMaskLayer: CAShapeLayer = {
        let path = UIBezierPath.init(roundedRect: self.bounds, byRoundingCorners: [.topLeft, .bottomLeft, .bottomRight, .topRight], cornerRadii: CGSize.init(width: 12, height: 12))
        let maskLayer = CAShapeLayer.init()
        maskLayer.frame = self.bounds
        maskLayer.path = path.cgPath
        return maskLayer
    }()
}

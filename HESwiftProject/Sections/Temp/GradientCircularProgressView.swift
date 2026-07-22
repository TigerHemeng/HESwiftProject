///
///code by chatgpt
///
import UIKit

class GradientCircularProgressView: UIView {
    private var shapeLayer = CAShapeLayer()
    private var gradientLayer = CAGradientLayer()
    private var backgroundLayer = CAShapeLayer()
    
    var startAngle: CGFloat = CGFloat.pi / 3.0 {
        didSet {
            updatePath()
        }
    }
    
    var endAngle: CGFloat = CGFloat.pi * 2.0  + CGFloat.pi / 3.0 {
        didSet {
            updatePath()
        }
    }
    
    var progressLineWidth: CGFloat = 4 {
        didSet {
            shapeLayer.lineWidth = progressLineWidth
            backgroundLayer.lineWidth = progressLineWidth
            updatePath()
        }
    }
    
    var bgColor: UIColor   = .white {
        didSet {
            backgroundLayer.strokeColor = bgColor.cgColor
        }
    }
    
    var gradientColors: [CGColor] = [UIColor.red.cgColor, UIColor.orange.cgColor] {
        didSet {
            gradientLayer.colors = gradientColors
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        // 创建并添加底色图层
        let backgroundPath = createCircularPath()
        backgroundLayer.path = backgroundPath.cgPath
        backgroundLayer.strokeColor = bgColor.cgColor
        backgroundLayer.lineWidth = progressLineWidth
        
        backgroundLayer.fillColor = UIColor.clear.cgColor
        backgroundLayer.lineCap = .round
        layer.addSublayer(backgroundLayer)
        
        // 创建并添加渐变图层
        let path = createCircularPath()
        shapeLayer.path = path.cgPath
        shapeLayer.lineWidth = progressLineWidth
        shapeLayer.strokeEnd = 0.0
        
        shapeLayer.strokeColor = UIColor.blue.cgColor //一定要设置一个填充色才可以
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineCap = .round
        shapeLayer.strokeEnd = 0.0
        layer.addSublayer(shapeLayer)
        
        gradientLayer.mask = shapeLayer
        gradientLayer.colors = gradientColors
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0)
        layer.addSublayer(gradientLayer)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // 更新图层的位置和大小
        backgroundLayer.frame = bounds
        gradientLayer.frame = bounds
        shapeLayer.frame = bounds
        
        // 更新路径
        updatePath()
        
    }
    
    private func createCircularPath() -> UIBezierPath {
        // 计算圆心和半径
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = (min(bounds.width, bounds.height) - progressLineWidth) / 2
        
        // 创建路径
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        
        return path
    }
    
    private func updatePath() {
        shapeLayer.path = createCircularPath().cgPath
        backgroundLayer.path = createCircularPath().cgPath
    }
    
    func setProgress(_ progress: CGFloat,animation:Bool = false) {
        // 禁用隐式动画
        CATransaction.begin()
        CATransaction.setDisableActions(!animation)
    
        shapeLayer.strokeEnd = progress

        CATransaction.commit()
  
    }
}


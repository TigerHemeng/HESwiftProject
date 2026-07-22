//
//  HETestViewController2.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/17.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

extension Double {
    /// Round to the specified number of decimal places
    func rounded(to places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
    
    /// Format as a thousandths string (retain the specified number of decimal places)
    /// e.g. 33323221.3343 -> "33,323,221.33"
    func formattedWithSeparator(decimalPlaces: Int = 2) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = decimalPlaces
        formatter.minimumFractionDigits = decimalPlaces
        formatter.roundingMode = .halfUp
        
        return formatter.string(from: NSNumber(value: self)) ?? String(format: "%.\(decimalPlaces)f", self)
    }
}

class HETestViewController2: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let button = UIButton.init(type: .custom)
        button.frame = CGRect.init(x: 100, y: 100, width: 100, height: 100)
        button.setTitle("pickImageSystem", for: .normal)
        button.setTitleColor(.red, for: .normal)
        button.addTarget(self, action: #selector(pickImage), for: .touchUpInside)
        self.view.addSubview(button)
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.frame = CGRect(x: 100, y: 100, width: 40, height: 40)
        shapeLayer.backgroundColor = UIColor.systemPink.cgColor
        shapeLayer.lineCap = .butt
        shapeLayer.fillColor = UIColor.blue.cgColor
        shapeLayer.strokeColor = UIColor.orange.cgColor
        shapeLayer.strokeStart = 0.0
        shapeLayer.strokeEnd = 0.6
        shapeLayer.lineWidth = 5.0
        shapeLayer.path = createCircularPath().cgPath
        self.view.layer.addSublayer(shapeLayer)
        
        let button1 = UIButton(type: .custom)
        button1.setTitle("lagging", for: .normal)
        button1.setTitleColor(.blue, for: .normal)
        button1.frame = CGRect(x: 100, y: 200, width: 100, height: 60)
        //button1.addTarget(self, action: #selector(laggingFunchahaha), for: .touchUpInside)
        button1.addTarget(self, action: #selector(test1), for: .touchUpInside)
        self.view.addSubview(button1)
        
        let label = UILabel(frame: CGRect(x: 100, y: 300, width: 300, height: 80))
        label.font = UIFont.systemFont(ofSize: 20)
        label.backgroundColor = .lightGray
        label.textColor = .red
        label.attributedText = formatOmitDecimalZero(numberString: "0.000000000012345678", subscriptFont: UIFont.systemFont(ofSize: 7))
        self.view.addSubview(label)
    }
    
    /// e.g.  0.0000123456 -> 0.0₄123456
    func formatOmitDecimalZero(numberString: String, subscriptFont: UIFont) -> NSAttributedString {
        let parts = numberString.split(separator: ".")
        guard let integerPart = parts.first, let decimalPart = parts.last else {
            return NSAttributedString(string: numberString)
        }
        
        let decimals = decimalPart.compactMap({$0.wholeNumberValue})
        guard let zeroLength = decimals.firstIndex(where: {$0 != 0}), zeroLength > 0 else {
            return NSAttributedString(string: numberString)
        }
        
        var decimalString = decimalPart
        let startIndex = decimalString.index(decimalString.startIndex, offsetBy: 0)
        let endIndex = decimalString.index(decimalString.startIndex, offsetBy: zeroLength)
        decimalString.replaceSubrange(startIndex..<endIndex, with: "0\(zeroLength)")
        let attrString = NSMutableAttributedString(string: String(decimalString), attributes: [:])
        attrString.addAttributes([.font: subscriptFont], range: NSRange(location: 1, length: "\(zeroLength)".count))
        attrString.insert(NSAttributedString(string: "\(integerPart)."), at: 0)
        return attrString
    }
    
    @objc func test1() {
//        Task {
//            let str = await asyncTest()
//        }
        self.testDispatchItems()
    }
    
    func asyncTest() async -> String {
        await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                continuation.resume(returning: "sd")
            }
        }
    }
    
    let workQueue = DispatchQueue(label: "com.webank.serialQueue")
    var item: DispatchWorkItem!
    func testDispatchItems() {
        item = DispatchWorkItem { [weak self] in
            print("item is start...")
            for _ in 0 ... 5 {
                if self?.item.isCancelled ?? true {
                    print("item isCancelled")
                    break
                }
                print("myObj.self")
                self?.heavyWork()
            }
            print("item is end...")
        }
        item.notify(queue: DispatchQueue.main, execute: {
            print("item?.notify(queue: DispatchQueue.main, exe!!!!")
        })
        workQueue.async {
            print("preview task start...")
            sleep(5)
            print("preview task end...")
        }
        workQueue.async(execute: item)
        // 延迟2s取消
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            self.item.cancel()
        }
    }
    func heavyWork() {
        sleep(1)
        print("heavyWork")
    }
    
    @objc func semp() {
        let semaphore = DispatchSemaphore(value: 0)
        DispatchQueue.global().asyncAfter(deadline: .now()+3) {
            for _ in 0..<3 {
                debugPrint("2")
                semaphore.signal()
            }
        }
        debugPrint("1")
        semaphore.wait()
        debugPrint("semaphore = \(semaphore)")
    }
    
    private func createCircularPath() -> UIBezierPath {
        // 计算圆心和半径
        let center = CGPoint(x: 20, y: 20)
        let radius = 15.0//(min(40.0, 40.0) - 10.0) / 2
        
        // 创建路径
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -Double.pi/2, endAngle: -Double.pi/2 + Double.pi * 2.0, clockwise: true)
        
        return path
    }
    
    
    @objc func pickImage() {
        let imagePicker = UIImagePickerController.init()
        imagePicker.sourceType = UIImagePickerController.SourceType.photoLibrary
        imagePicker.delegate = self
        self.present(imagePicker, animated: true, completion: nil)
    }
    
    lazy var progressLayer: CAShapeLayer = {
        let bgLayer = CALayer()
        bgLayer.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        bgLayer.backgroundColor = UIColor.clear.cgColor
        bgLayer.borderWidth = 4
        bgLayer.borderColor = UIColor.white.cgColor
        bgLayer.cornerRadius = 20
        bgLayer.masksToBounds = true
        self.view.layer.addSublayer(bgLayer)
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.backgroundColor = UIColor.clear.cgColor
        shapeLayer.lineCap = .round
        shapeLayer.fillColor = UIColor.white.cgColor
        shapeLayer.strokeEnd = 0.0
        self.view.layer.addSublayer(shapeLayer)
        
        // 计算圆心和半径
        let center = CGPoint(x: 20.0, y: 20.0)
        let radius = (min(20.0, 20.0) - 4.0) / 2
        // 创建路径
        let path = UIBezierPath(arcCenter: center, radius: radius, startAngle: -Double.pi/2, endAngle: -Double.pi/2 + Double.pi * 2.0, clockwise: true)
        shapeLayer.path = path.cgPath
        return shapeLayer
    }()
    func setProgress(_ progress: CGFloat,animation:Bool = false) {
        // 禁用隐式动画
        CATransaction.begin()
        CATransaction.setDisableActions(!animation)
    
        progressLayer.strokeEnd = progress

        CATransaction.commit()
  
    }
    
    @objc func laggingFunchahaha() {
        laggingFuncXixi()
    }
    func laggingFuncXixi() {
        laggingFuncLele()
    }
    func laggingFuncLele() {
        print("1")
        HELog("laggingFunc")
        for i in 0..<400000 {
            var arr: [Int] = []
            arr.append(i)
        }
        laggingFuncDada()
        HELog("laggingFunc end")
    }
    func laggingFuncDada() {
        print("2")
    }
}

extension HETestViewController2: UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)
        
        let type = info[UIImagePickerController.InfoKey.mediaType] as! String
        print("media type = \(type)")//public.image
        
        if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            let data: CFData = image.jpegData(compressionQuality: 1.0)! as CFData
            let imageSource = CGImageSourceCreateWithData(data, nil)
            let imageInfo = CGImageSourceCopyPropertiesAtIndex(imageSource!, 0, nil)
            print(imageInfo ?? "no imageInfo")
//            let key = Unmanaged.passRetained(kCGImagePropertyExifDictionary).autorelease().toOpaque()
//            let p = CFDictionaryGetValue(imageInfo!, key)
//            let result = Unmanaged<NSString>.fromOpaque(p!).takeUnretainedValue()
            
        }
        
    }
}


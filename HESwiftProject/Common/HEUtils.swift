//
//  HEUtils.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/20.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit
import AdSupport //获取idfa
import CoreTelephony//获取sim卡信息
import Photos

class HEUtils: NSObject {
    
    
    // MARK: - Public
    ///return versionStr  e.g. 1.0.0.22
    public static let getAppVersionStr: String = {
        let version = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as! String
        let build = Bundle.main.infoDictionary!["CFBundleVersion"] as! String
        let appVersion: String = version + "." + build
        return appVersion
    }()
    
    public static let getIDFA: String = {
        return ASIdentifierManager.shared().advertisingIdentifier.uuidString;
    }()
        
    /// return version e.g. 101
    public static func getAppVersionNum() -> Int {
        let version = Bundle.main.infoDictionary!["CFBundleShortVersionString"] as! String
        let versionNum = Int(version.replacingOccurrences(of: ".", with: ""))
        return versionNum ?? 0
    }
    
    ///获取sim卡信息 运营商
    public static let getSimCarrier: String? = {
        let carrier = CTTelephonyNetworkInfo.init().subscriberCellularProvider
        return carrier?.carrierName
    }()
    
    public static func getHapiUserAgent() -> String {
        let appVer = HEUtils.getAppVersionStr
        let modelName = HESystemUtils.getMachineModelName()
        let osVer = UIDevice.current.systemVersion
        let osName = UIDevice.current.systemName
        let userAgent = "iOS Hapi/\(appVer) (\(modelName); \(osName) \(osVer))"
        return userAgent;
    }
    
    public static func isFromAppStore() -> Bool {
        let receiptURLString = Bundle.main.appStoreReceiptURL?.path
        let isFromAppStore = receiptURLString?.range(of: "sandboxReceipt") == nil
        return isFromAppStore
    }
    
    ///获取屏幕最上层的窗口
    static func lastWindow() -> UIWindow {
        let windows = UIApplication.shared.windows
        for window in windows.reversed() where window.isKind(of: UIWindow.self) {
            if window.bounds.equalTo(UIScreen.main.bounds) {
                return window
            }
        }
        return UIApplication.shared.keyWindow!
    }
    
    ///获取显示在最上层的ViewController
    public static func topViewController() -> UIViewController {
        let rootVC = UIApplication.shared.delegate?.window!!.rootViewController
        return findTopViewController(with: rootVC!)
    }
    
    private static func findTopViewController(with viewController: UIViewController) -> UIViewController {
        if let presentedVC = viewController.presentedViewController {
            return findTopViewController(with: presentedVC)
        } else if let navigationController = viewController as? UINavigationController {
            // Return top view
            if navigationController.viewControllers.count > 0 {
                return findTopViewController(with: navigationController.topViewController!)
            } else {
                return navigationController
            }
        } else if let tabBarController = viewController as? UITabBarController {
            // Return visible view
            if let viewControllers = tabBarController.viewControllers, viewControllers.count > 0 {
                return findTopViewController(with: tabBarController.selectedViewController!)
            } else {
                return tabBarController
            }
        } else if let splitViewController = viewController as? UISplitViewController {
            if splitViewController.viewControllers.count > 0 {
                return findTopViewController(with: splitViewController.viewControllers.last!)
            } else {
                return splitViewController
            }
        } else {
            return viewController
        }
    }
    
    ///检测当前设备是否连接耳机或者连接蓝牙
    public static func isHeadsetPluggedInOrLinkBluetooth() -> Bool {
        let route: AVAudioSessionRouteDescription = AVAudioSession.sharedInstance().currentRoute
        for desc in route.outputs {
            if desc.portType == AVAudioSession.Port.headphones || desc.portType == AVAudioSession.Port.bluetoothA2DP || desc.portType == AVAudioSession.Port.bluetoothLE || desc.portType == AVAudioSession.Port.builtInReceiver {
                return true
            }
        }
        return false
    }
    
    // MARK: UI Generate
    static func generateRoundMaskLayer(corners: UIRectCorner, cornerRadii: CGFloat, rect: CGRect) -> CAShapeLayer{
        let maskPath = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: cornerRadii, height: cornerRadii))
        let maskLayer = CAShapeLayer()
        maskLayer.frame = rect
        maskLayer.path = maskPath.cgPath
        return maskLayer
    }
    
    static func generateGradientLayer(frame: CGRect) -> CAGradientLayer {
        let gradientLayer = CAGradientLayer.init()
        gradientLayer.startPoint = CGPoint.init(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint.init(x: 1.0, y: 0.5)
        gradientLayer.colors = [HEColor(hexStr: "#75CDFF").cgColor, HEColor(hexStr: "#5E81FF").cgColor,]
        gradientLayer.locations = [0, 1.0]
        gradientLayer.frame = frame
        return gradientLayer
    }
    
    // MARK: - 数模转换
    /// 将原始的数组数据转换成自定义的model数组
    /*
     Swift系统转模型工具JSONDecoder：https://www.jianshu.com/p/47ecf3388d9d
     
     struct UserInfo: Codable {
         var name: String = ""
         var age: Int = 10
     }

     let data: [String: Any] = ["name": "Tom"]
     if let jsonData = try? JSONSerialization.data(withJSONObject: data, options: JSONSerialization.WritingOptions.prettyPrinted) {
         let decoder = JSONDecoder.init()
         do {
             let model = try decoder.decode(UserInfo.self, from: jsonData)
             HELog("name = \(model.name), age = \(model.age)")
         } catch let(error) {
             HELog("error = \(error)")
         }
     }
     */
    public static func converntToModel<T: Decodable>(_ type: T.Type, from data: [Any]) -> [T] {
        let decoder = JSONDecoder.init()
        var models = [T]()
        for dic in data {
            guard let jsonData = try? JSONSerialization.data(withJSONObject: dic, options: JSONSerialization.WritingOptions.prettyPrinted), let model = try? decoder.decode(T.self, from: jsonData) else {
                continue
            }
            models.append(model)
        }
        return models
    }
    
    /// Array/Dictionary to String
    public static func converntToJsonStringFromObject(object: Any) -> String {
        let data = try? JSONSerialization.data(withJSONObject: object, options: JSONSerialization.WritingOptions.prettyPrinted)
        if let jsonData = data {
            let jsonString = String.init(data: jsonData, encoding: String.Encoding.utf8)
            return jsonString ?? ""
        }
        return ""
    }
    
    /// String to Array/Dictionary
    public static func converntToObjectFrom(jsonString: String) -> Any? {
        let data = jsonString.data(using: .utf8)
        if let jsonData = data {
            let object = try? JSONSerialization.jsonObject(with: jsonData, options: JSONSerialization.ReadingOptions.mutableContainers)
            return object
        }
        return nil
    }
    
    
    // MARK: - Log
    ///get address of object
    static func address(of object: UnsafeRawPointer) -> String {
        let addr = Int(bitPattern: object)
        return String(format: "%p", addr)
    }
    
    static func logIvarList(aClass: AnyClass) {
        var count: UInt32 = 0
        if let ivars = class_copyIvarList(aClass, &count) {
            for i in 0..<count {
                let ivar = ivars[Int(i)]
                guard let type = ivar_getTypeEncoding(ivar), let name = ivar_getName(ivar) else {
                    continue
                }
                debugPrint("ivar type: \(String.init(cString: type)),name = \(String.init(cString: name))")
            }
            free(ivars)
        }
    }
    
    static func logMethodList(aClass: AnyClass) {
        var count: UInt32 = 0
        if let methods = class_copyMethodList(aClass, &count) {
            for i in 0..<count {
                let method = methods[Int(i)]
                let selector = method_getName(method)
                debugPrint("method name = \(selector)")
            }
            free(methods)
        }
    }
    
    ///HELog 打印的日期格式
    public static let getDateFormatterOfLog: DateFormatter = {
        let formatter = DateFormatter.init()
        formatter.dateStyle = DateFormatter.Style.medium
        formatter.timeStyle = DateFormatter.Style.short
        formatter.dateFormat = "HH:mm:ss:SSSS"
        return formatter
    }()
    
    
    // MARK: - Image
    ///不解码的情况下对图片进行缩放,使用ImageIO的接口，避免调用UIImage的drawInRect:方法执行带来的中间bitmap的产生。可以在不产生Dirty Memory的情况下，直接读取图像大小和元数据信息，不会带来额外的内存开销。其内存消耗即为目标尺寸需要的内存
    ///downsampling过程非常占用CPU资源，一定要放到异步线程去执行，会阻塞主线程。
    ///https://triplecc.github.io/2016/03/17/2016-03-17-sdwebimageshe-zhi-da-chi-cun-tu-pian-beng-kui-wen-ti/
     static func downsampling(data: Data, imageSize: CGSize) -> UIImage? {
        //设置kCGImageSourceShouldCache为false，避免缓存解码后的数据，64位设置上默认是开启缓存的，（很好理解，因为下次使用该图片的时候，可能场景不同，需要生成的缩略图大小是不同的，显然不能做缓存处理）
        let sourceOpt = [kCGImageSourceShouldCache : false] as CFDictionary
        //let source = CGImageSourceCreateWithURL(imageURL as CFURL, sourceOpt)!
        guard let imageSource = CGImageSourceCreateWithData(data as CFData, sourceOpt) else {
            return nil
        }
        
        let maxDimensionInPixels = max(imageSize.width, imageSize.height) * UIScreen.main.scale
        let options = [kCGImageSourceCreateThumbnailWithTransform: true,
                       kCGImageSourceCreateThumbnailFromImageAlways: true,
                       kCGImageSourceShouldCacheImmediately: true,//可以设置为true，避免在需要渲染的时候才做图片解码。默认是false，不会立即进行解码渲染，而是在屏幕上显示时才去渲染。
                       kCGImageSourceThumbnailMaxPixelSize: maxDimensionInPixels] as CFDictionary
        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, options) else { return nil}
        return UIImage.init(cgImage: thumbnail)
    }
    
    ///根据传入的图片名称，返回一个具有图像渲染器的UIImage,setImage时不需要解码，从而优化内存使用
    static func drawImageUsingUIGraphicsImageRenderer(name: String, size: CGSize) -> UIImage {
        let image = UIImage.init(named: name)
        //UIGraphicsImageRenderer渲染大图时间略久，但是竟然几乎没消耗内存，只是渲染时偶然升高一些
        let imageRender = UIGraphicsImageRenderer.init(size: size)
        return imageRender.image { (context) in
            image?.draw(in: CGRect.init(origin: .zero, size: size))
        }
    }
    
    static func snapshotImage(view: UIView) -> UIImage {
        let format = UIGraphicsImageRendererFormat.init()
        format.prefersExtendedRange = true
        //format.preferredRange = true
        let imageRender = UIGraphicsImageRenderer.init(bounds: view.bounds, format: format)//不设置format则系统会用默认的
        let image = imageRender.image { (context) in
            context.cgContext.concatenate(CGAffineTransform.identity.scaledBy(x: 1, y: 1))
            view.layer.render(in: context.cgContext)
        }
        return image
    }
    
    
    static func decodingImage(_ image: UIImage) -> UIImage {
        // 1. 从 UIImage 对象中获取 CGImageRef 的引用。这两个结构是苹果在不同层级上对图片的表示方式，UIImage 属于 UIKit，是 UI 层级图片的抽象，用于图片的展示；CGImageRef 是 QuartzCore 中的一个结构体指针，用C语言编写，用来创建像素位图，可以通过操作存储的像素位来编辑图片。
        guard let cgImage = image.cgImage else {
            return image
        }
        // 2. 调用 UIImage 的 +colorSpaceForImageRef: 方法来获取原始图片的颜色空间参数。
        let colorSpace = cgImage.colorSpace
        let width = cgImage.width
        let height = cgImage.height
        // 3. 计算图片解码后每行需要的比特数，由两个参数相乘得到：每行的像素数 width，和存储一个像素需要的比特数4(这里的4，其实是由每张图片的像素格式和像素组合来决定的)
        let bytesPerRow = 4 * width
        // 4. 最关键的函数：调用 CGBitmapContextCreate() 方法，生成一个空白的图片绘制上下文，我们传入了上述的一些参数，指定了图片的大小、颜色空间、像素排列等等属性。
        
        
        return image
    }
    
    static func gaussianBlurEffectImage(_ image: UIImage, blurRadius: CGFloat? = nil) -> UIImage? {
        let filter = CIFilter.init(name: "CIGaussianBlur")
        filter?.setDefaults()
        filter?.setValue(CIImage.init(image: image), forKey: kCIInputImageKey)
        if let radius = blurRadius {
            // 设置模糊半径值（越大越模糊），默认大概是value=10左右的效果
            filter?.setValue(radius, forKey: kCIInputRadiusKey)
        }
        guard let outputImage = filter?.outputImage else {
            return image
        }
        let rect = CGRect (origin:  CGPoint .zero, size: image.size)
        let context = CIContext.init()
        guard let cgImage = context.createCGImage(outputImage, from: rect) else {
            return image
        }
        return UIImage.init(cgImage: cgImage)
    }
}



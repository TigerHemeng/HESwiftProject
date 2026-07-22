//
//  ViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/6/22.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

//MARK: - 工程配置
/*
 1、出口合规证明，不需要的话 info.plist 设置App Uses Non-Exempt Encryption NO
 2、代码中不能使用UIWebview       检查哪些文件包含  grep -r UIWebView .
 3、App支持方向设置：在info.plist文件中区分iPhone和iPad分别设置
 4、App在商店里 语言显示 改为ZH(简体中文)，默认是EN(英文)
    Info.plist文件 添加键值对
    Localization native development region  -- China
 5、Debug模式生成dYSM文件：TARGETS--Build Settings--Build Options--Debug Information Format--Debug 选择 DWARF with dSYM File
 6、编译指令仅支持arm64：TARGETS--Build Settings--Architectures 改为arm64
 */

class ViewController: UIViewController {
    var 元组 = (code:110, desc:"haha")
    let array: Array<Any> = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        print(元组.1,"11")
        
        let view = UIImageView.init(frame: CGRect.init(x: 100, y: 100, width: 100, height: 100))
        view.image = UIImage.init(named: "abc")
        //优化方案1：使用贝塞尔曲线UIBezierPath和Core Graphics框架画出一个圆角
        UIGraphicsBeginImageContextWithOptions(view.bounds.size,false,1.0)
        //使用贝塞尔曲线画出一个圆形图
        UIBezierPath.init(roundedRect: view.bounds, cornerRadius: view.frame.size.width).addClip()
        view.draw(view.bounds)
        view.image = UIGraphicsGetImageFromCurrentImageContext()
        //结束画图
        UIGraphicsEndImageContext()
        self.view.addSubview(view)
        
        let label = UILabel.init(frame: CGRect.init(x: 100, y: 300, width: 100, height: 100))
        // 重点在此！！设置视图的图层背景色，千万不要直接设置 label.backgroundColor
        label.layer.backgroundColor = UIColor.lightGray.cgColor
        label.layer.cornerRadius = 50
        label.text = 元组.1
        self.view.addSubview(label)
        
        
        /*
         UIKit性能优化
         
         Color Blended Layers：检测哪里发生了图层混合，并用红色标记出来，正常的是绿色
         1、尽量设置没有透明度的backgroundColor，经过实测， 设置为clearColor不会造成图层混合，只有设置带有透明度的backgroundColor才会造成图层混合
         2、UIImageView设置带有alhpa通道的图片会造成图层混合
         3、设置text的UILabel会有图层混合，因为此时label多了一个sublayer
         
         Color Hits Green and Misses Red：它表示如果命中缓存则显示为绿色，否则显示为红色， 显然绿色越多越好，红色越少越好
         当 UIView.layer.shouldRasterize = YES 时，耗时的图片绘制会被缓存，并当做一个简单的扁平图片来呈现。这时候，如果页面的其他区块(比如 UITableViewCell 的复用)使用缓存直接命中，就显示绿色，反之，如果不命中，这时就显示红色。红色越多，性能越差。因为栅格化生成缓存的过程是有开销的，如果缓存能被大量命中和有效使用，则总体上会降低开销，反之则意味着要频繁生成新的缓存，这会让性能问题雪上加霜
         光栅化的缓存机制是一把双刃剑，先写入缓存再读取有可能消耗较多的时间。因此光栅化仅适用于较复杂的、 静态的效果，光栅化缓存中的对象有效期只有100ms，即如果在0.1s内没有被使用就会自动从缓存中清理出去
         光栅化会导致离屏渲染
         
         Color Copied Images
         对于 GPU 不支持的色彩格式的图片只能由 CPU 来处理，把这样的图片标为蓝色。蓝色越多，性能越差
         
         Color Layer Formats
         
         Color Immediately
         默认情况下Core Animation工具以每毫秒10次的频率更新图层调试颜色，如果勾选这个选项则移除10ms的延迟。对某些情况需要这样，但是有可能影响正常帧数的测试
         
         Color Misaligned Images
         这个选项检查了图片是否被缩放，以及像素是否对齐。被放缩的图片会被标记为黄色，像素不对齐则会标注为紫色。黄色、紫色越多，性能越差
         尽量保证图片资源的尺寸和控件的尺寸相等，避免不必要的缩放
         
         Color Offscreen-Rendered Yellow
         这个选项会把那些离屏渲染的图层显示为黄色。黄色越多，性能越差
         以下情况可能会导致触发离屏渲染：
         (1)重写drawRect方法
         (2)view.clipsToBounds/layer.masksToBounds = true
         (3)为图层设置遮罩layer.mask，模糊效果也是一种mask
         (4)将图层layer.allowsGroupOpacity属性设置为YES和layer.opacity小于1.0
         (4)有阴影效果(layer.shadow*)
         (5)光栅化 layer.shouldRasterize = true
         (6)文本（任何种类，包括UILabel，CATextLayer，Core Text等）
         设置cornerRadius本身并不会导致离屏渲染，设置masksToBounds会导致离屏渲染。
         如果有阴影效果，可以通过设置阴影路径view.layer.shadowPath = UIBezierPath.init(rect: view.bounds).cgPath 来消除离屏渲染，如果没有手动指定，Core Animation会去自动计算，这就会触发离屏渲染。
         切圆角优化：
         UIView：直接设置layer.cornerRadius即可，其他控件不行，因为UILabel、UIButton 这些控件多了一些sublayer
         UILabel: 千万不要直接设置 label.backgroundColor,设置layer.backgroundColor和layer.cornerRadius
         UIButton：纯色的圆角背景可以通过代码生成一张圆角image，设置setBackgroundImage
         UIImageView：贝塞尔曲线画圆生成一个圆角image
         
         Color Compositing Fast-Path Blue
         这个选项会把任何直接使用 OpenGL 绘制的图层显示为蓝色。蓝色越多，性能越好。如果仅仅使用 UIKit 或者 Core Animation 的 API，那么不会有任何效果
         
         Flash updated Regions
         这个选项会把重绘的内容显示为黄色。不该出现的黄色越多，性能越差。通常我们希望只是更新的部分被标记完黄色
         */
        
    }


}


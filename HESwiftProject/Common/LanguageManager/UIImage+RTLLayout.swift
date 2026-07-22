//
//  UIImage+RTLLayout.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/10/23.
//

import UIKit

extension UIImage: HECompatible {}

public extension HEWrapper where Base == UIImage {
    /// 根据当前语言判断是否返回镜像后的图片。带有方向的图片可以使用该方法
    func rightToLeftLayout() -> UIImage {
        if HELanguageManager.shared.isRTLLayout() {
            return UIImage(cgImage: base.cgImage!, scale: base.scale, orientation: .upMirrored)
        }
        return base
    }
}

//
//  UIColor+Extension.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/11/20.
//  Copyright © 2023 hemeng. All rights reserved.
//

extension UIColor: HECompatible {}
extension HEWrapper where Base == UIColor {
    /// colorRGB(0xFFFFFF, alpha: 1.0)
    public static func colorRGB(_ rgbValue: UInt, alpha: Double = 1.0) -> UIColor {
        UIColor.init(red: CGFloat(Double((rgbValue & 0xFF0000) >> 16) / 255.0), green: CGFloat(Double((rgbValue & 0xFF00) >> 8) / 255.0), blue: CGFloat(Double(rgbValue & 0xFF) / 255.0), alpha: CGFloat(alpha))
    }
    
    /// Creates and returns a color object from hex string.
    /// @discussion:
    /// Valid format: #RGB #RGBA #RRGGBB #RRGGBBAA 0xRGB ...
    /// The `#` or "0x" sign is not required.
    /// The alpha will be set to 1.0 if there is no alpha component.
    /// It will return nil when an error occurs in parsing.
    /// - Parameters:
    ///  - hexStr: The hex string value for the new color, example: @"0xF0F", @"66ccff", @"#66CCFF88"
    ///  - alpha: 颜色透明度
    public static func colorWithHexString(_ hexStr: String, alpha: CGFloat? = nil) -> UIColor? {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        if hexStrToRGBA(str: hexStr, r: &r, g: &g, b: &b, a: &a) {
            return UIColor.init(red: r, green: g, blue: b, alpha: alpha == nil ? a : alpha!)
        }
        return nil
    }

    private static func hexStrToRGBA(str: String, r: inout CGFloat, g: inout CGFloat, b: inout CGFloat, a: inout CGFloat) -> Bool {
        var str = str.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if str.hasPrefix("#") {
            str = str.he.subString(from: 1)
        } else if str.hasPrefix("0X") {
            str = str.he.subString(from: 2)
        }
        
        let length = str.count
        //         RGB            RGBA          RRGGBB        RRGGBBAA
        if length != 3 && length != 4 && length != 6 && length != 8 {
            return false
        }
        
        //RGB,RGBA,RRGGBB,RRGGBBAA
        if length < 5 {
            r = hexStrToInt(str: str.he.subString(from: 0, to: 0)) / 255.0
            g = hexStrToInt(str: str.he.subString(from: 1, to: 1)) / 255.0
            b = hexStrToInt(str: str.he.subString(from: 2, to: 2)) / 255.0
            if length == 4 {
                a = hexStrToInt(str: str.he.subString(from: 3, to: 3)) / 255.0
            } else {
                a = 1.0
            }
        } else {
            r = hexStrToInt(str: str.he.subString(from: 0, to: 1)) / 255.0
            g = hexStrToInt(str: str.he.subString(from: 2, to: 3)) / 255.0
            b = hexStrToInt(str: str.he.subString(from: 4, to: 5)) / 255.0
            if length == 8 {
                a = hexStrToInt(str: str.he.subString(from: 6, to: 7)) / 255.0
            } else {
                a = 1.0
            }
        }
        return true
    }

    private static func hexStrToInt(str: String) -> CGFloat {
        let a = Scanner.init(string: str)
        var b: UInt32 = 0
        let _ = withUnsafeMutablePointer(to: &b) {
            a.scanHexInt32($0)
        }
        return CGFloat(b)
    }
}

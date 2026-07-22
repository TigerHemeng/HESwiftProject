//
//  HELabel.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/5/11.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

class HELabel: UILabel {
//    @IBInspectable
//    var paddingLeft: CGFloat {
//        get { return contentInsets.left }
//        set { contentInsets.left = newValue }
//    }
    /*
     也可以通过NSMutableParagraphStyle富文本的方式设置边距
     NSMutableParagraphStyle *style =  [[NSParagraphStyle defaultParagraphStyle] mutableCopy];
     style.alignment = NSTextAlignmentJustified;
     style.firstLineHeadIndent = 10.0f;
     style.headIndent = 10.0f;
     style.tailIndent = -10.0f;
     */
    var contentInsets: UIEdgeInsets = .zero
    
    //修改绘制文字的区域，edgeInsets增加bounds
    override func textRect(forBounds bounds: CGRect, limitedToNumberOfLines numberOfLines: Int) -> CGRect {
        /*
         调用父类该方法
         注意传入的 bounds.inset(by: insets)，bounds是真正的绘图区域
         */
        var rect = super.textRect(forBounds: bounds.inset(by: contentInsets), limitedToNumberOfLines: numberOfLines)
        //根据edgeInsets，修改绘制文字的bounds
        rect.origin.x -= contentInsets.left
        rect.origin.y -= contentInsets.top
        rect.size.width += (contentInsets.left + contentInsets.right)
        rect.size.height += (contentInsets.top + contentInsets.bottom)
        return rect
    }
    
    //绘制文字
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }

}

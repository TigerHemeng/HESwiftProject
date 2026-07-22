//
//  HEScrollView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2025/5/29.
//  Copyright © 2025 hemeng. All rights reserved.
//

import Foundation

class HEScrollView: UIView {
    
}

extension HEScrollView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        //scrollView.setContentOffset(<#T##contentOffset: CGPoint##CGPoint#>, animated: <#T##Bool#>)
        //scrollView.contentOffset.x =
        // 设置偏移量也会触发`scrollViewDidScroll`回调，不会触发 scrollViewDidEndDecelerating之类的回调
        
        //scrollView.isDragging 滑动是否由拖拽触发的，如果设置偏移量触发scrollViewDidScroll的回调，isDragging=false
        //scrollView.isTracking 手指实际是否还在屏幕上追踪
        //scrollView.isDecelerating 是否开始减速，一般是手指松开开始减速
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let index = Int(round(scrollView.contentOffset.x / scrollView.frame.size.width))
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        //解决缓慢滑动时，可能会造成的scrollViewDidEndDecelerating不执行，造成tabBarView的currentIndenx不准确的问题
        if !decelerate {
            let index = Int(round(scrollView.contentOffset.x / scrollView.frame.size.width))
        }
    }
}

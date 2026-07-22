//
//  NestedSegmentedTitleView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

/// 仅支持title按钮宽度等分的模式
public class NestedSegmentedTitleView: UIView {
    private let originButtonTag = 1500
    private var buttonWidth: CGFloat = 0
    private var buttons: [UIButton] = []
    private var selectedButton: UIButton?
    private var updateIndexBlock: ((_ index: Int) -> Void)?
    private lazy var sliderView: UIView = {
        let sliderView = UIView()
        sliderView.layer.cornerRadius = 1.5
        return sliderView
    }()
    
    init(frame: CGRect, titles: [String], updateIndexBlock: @escaping ((_ index: Int) -> Void)) {
        super.init(frame: frame)
        
        self.updateIndexBlock = updateIndexBlock
        
        for i in 0..<titles.count {
            self.buttonWidth = floor(frame.width / Double(titles.count))
            let button = UIButton(type: .custom)
            button.setTitle(titles[i], for: .normal)
            button.tag = self.originButtonTag + i
            button.addTarget(self, action: #selector(buttonAction), for: .touchUpInside)
            self.addSubview(button)
            button.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(self.buttonWidth*CGFloat(i))
                make.width.equalTo(self.buttonWidth)
                make.top.bottom.equalToSuperview()
            }
            
            self.buttons.append(button)
        }
        
        self.sliderView.frame = CGRect(x: 0, y: self.bounds.height - 3, width: 63, height: 3)
        self.addSubview(self.sliderView)
        
        self.updatePresentationData()
        self.updateSelectedButtonWithIndex(0)
        self.updateSliderProgress(0)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updatePresentationData() {
        self.backgroundColor = .white
        
        self.buttons.forEach { button in
            button.setTitleColor(.black, for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        }
        self.selectedButton?.setTitleColor(.blue, for: .normal)
        
        self.sliderView.backgroundColor = .blue
    }
    
    @objc private func buttonAction(_ sender: UIButton) {
        guard sender != self.selectedButton else {
            return
        }
        
        let i = sender.tag - self.originButtonTag
        self.updateSelectedButtonWithIndex(i)
        self.updateIndexBlock?(i)
    }
    
    func updateSelectedButtonWithIndex(_ index: Int) {
        if let selectedButton = self.selectedButton, index == selectedButton.tag - self.originButtonTag {
            return
        }
        
        guard let button = self.viewWithTag(self.originButtonTag + index) as? UIButton else { return }
        self.selectedButton?.setTitleColor(.black, for: .normal)
        button.setTitleColor(.blue, for: .normal)
        self.selectedButton = button
    }
    
    /// 主要在scrollViewDidScroll中同步滑动进度使用，这里的滑动进度是指sliderView的当前位置和可滑动范围的比例
    func updateSliderProgress(_ progress: Double) {
        let origin = self.buttonWidth / 2 - (self.sliderView.bounds.width / 2)
        self.sliderView.frame.origin.x = origin + Double(self.buttons.count - 1) * self.buttonWidth * progress
    }
}

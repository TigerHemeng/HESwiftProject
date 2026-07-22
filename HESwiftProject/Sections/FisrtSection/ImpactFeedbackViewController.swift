//
//  ImpactFeedbackViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/6.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class ImpactFeedbackViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // 自定义UISegmentedControl样式：https://www.myhanson.com/2017/05/09/%E8%87%AA%E5%AE%9A%E4%B9%89%20UISegmentedControl%20%E6%A0%B7%E5%BC%8F/
        let segmentedControl = UISegmentedControl.init(items: ["light", "medium", "heavy", "soft", "rigid"])
        segmentedControl.frame = CGRect(x: 0, y: 20, width: self.view.bounds.width, height: 40)
        // 设置为true时按钮根据文案宽度等比撑满segmentedControl
        segmentedControl.apportionsSegmentWidthsByContent = true
        // 选中的按钮背景色
        segmentedControl.selectedSegmentTintColor = .systemBlue
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        self.view.addSubview(segmentedControl)
        
    }
    
    @objc private func segmentedControlChanged(sender: UISegmentedControl) {
        let styles: [UIImpactFeedbackGenerator.FeedbackStyle] = [.light, .medium, .heavy, .soft, .rigid]
        let index = sender.selectedSegmentIndex
        let generator = UIImpactFeedbackGenerator(style: styles[index])
        generator.impactOccurred()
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

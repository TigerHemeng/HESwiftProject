//
//  HEFPSLabel.swift
//  hapi
//
//  Created by HeMeng on 2020/7/1.
//  Copyright © 2020 youxi. All rights reserved.
//

import UIKit

/**
 Show Screen FPS...
 
 The maximum fps in OSX/iOS Simulator is 60.00.
 The maximum fps on iPhone is 59.97.
 The maxmium fps on iPad is 60.0.
 */

class HEFPSLabel: UILabel {
    
    private var link: CADisplayLink!
    private var count = 0
    private var lastTime: TimeInterval = 0
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.textAlignment = .center
        self.font = UIFont.systemFont(ofSize: 10)
        link = CADisplayLink.init(target: self, selector: #selector(trick))
        link.add(to: RunLoop.main, forMode: .common)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        print("销毁了 HPFPSLabel")
    }
    
    @objc private func trick() {
        if (lastTime == 0) {
            lastTime = link.timestamp
            return
        }

        count += 1
        let delta = link.timestamp - lastTime
        guard delta >= 1 else {
            return
        }

        lastTime = link.timestamp
        let fps = TimeInterval(count) / delta
        count = 0

        let progress = fps / 60.0
        let color = UIColor.init(hue: 0.27 * (CGFloat(progress) - 0.2), saturation: 1, brightness: 0.9, alpha: 1)

        self.text = String.init(format: "%.1ffps", fps)
        self.textColor = color
    }
    
    func stopLink() {
        link.invalidate()
    }
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */

}

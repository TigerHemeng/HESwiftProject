//
//  ObjectCollideViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/14.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit

class ObjectCollideViewController: HEViewController {
    
    private let avatarWH: CGFloat = 60.0
    private var avatars: [UIView] = []
    private var animatingAvatars: [UIView] = []
    private lazy var animateContainerView: UIView = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.addSubview(animateContainerView)
        animateContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        for _ in 0..<5 {
            addAvatar()
        }
        
        let link = CADisplayLink(target: self, selector: #selector(checkCollide))
        link.add(to: RunLoop.main, forMode: .common)
    }
    
    private func addAvatar() {
        let view = UIView()
        view.backgroundColor = UIColor(red: CGFloat(arc4random_uniform(255)) / 255.0, green: CGFloat(arc4random_uniform(255)) / 255.0, blue: CGFloat(arc4random_uniform(255)) / 255.0, alpha: 1.0)
        view.layer.cornerRadius = avatarWH / 2
        view.frame.size = CGSize(width: avatarWH, height: avatarWH)
        view.frame.origin = CGPoint(x: self.randomX(), y: self.view.bounds.height)
        animateContainerView.addSubview(view)
        avatars.append(view)
        
        moveAnimate(view: view)
    }
    
    private func moveAnimate(view: UIView) {
        let fromOrigin = view.frame.origin
        let toOrigin = CGPoint(x: self.randomX(), y: CGFloat(arc4random() % UInt32(self.view.bounds.height - avatarWH)))
        let distance = distance(point1: fromOrigin, point2: toOrigin)
        let v: CGFloat = 12.0 // 12.0px/s
        let duration = distance / v
        UIView.animate(withDuration: duration) {
            view.frame.origin = toOrigin
        } completion: { isFinish in
            self.moveAnimate(view: view)
        }
    }
    
    private var isAvailableCollide = true
    @objc private func checkCollide() {
        guard avatars.count > 1 else { return }
        for i in 0..<avatars.count {
            for j in (i+1)..<avatars.count {
                let avatar1 = avatars[i]
                let avatar2 = avatars[j]
                if isCollide(view1: avatar1, view2: avatar2) {
                    if isAvailableCollide {
                        isAvailableCollide = false
                        HELog("碰撞了")
                        let generator = UIImpactFeedbackGenerator(style: .heavy)
                        generator.impactOccurred()
                    }
                    return
                }
            }
        }
        isAvailableCollide = true
    }
    
    private func isCollide(view1: UIView, view2: UIView) -> Bool {
        guard let center1 = view1.layer.presentation()?.position, let center2 = view2.layer.presentation()?.position else {
            return false
        }
        
        let distance = distance(point1: center1, point2: center2)
        return distance <= avatarWH ? true : false
    }
    
    private func randomX() -> CGFloat {
        return CGFloat(arc4random() % UInt32(self.view.bounds.width - self.avatarWH))
    }
    
    private func distance(point1: CGPoint, point2: CGPoint) -> CGFloat {
        return sqrt(pow((point1.x - point2.x), 2) + pow((point1.y - point2.y), 2))
    }
}

//
//  HETabBarController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HETabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = .white
        self.delegate = self
        setupViewControllers()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return self.selectedViewController?.preferredStatusBarStyle ?? UIStatusBarStyle.default
    }

    override var prefersStatusBarHidden: Bool {
        return self.selectedViewController?.prefersStatusBarHidden ?? false
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return self.selectedViewController?.supportedInterfaceOrientations ?? UIInterfaceOrientationMask.portrait
    }
    
    override var shouldAutorotate: Bool {
        return self.selectedViewController?.shouldAutorotate ?? false
    }
}

extension HETabBarController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if viewController is HEHomeViewController {
            
        }
        return true
    }
}

extension HETabBarController {
    private func setupViewControllers() {
        let homeVC = HEHomeViewController()
        homeVC.title = "Home"
        let homeNC = HENavigationController.init(rootViewController: homeVC)
        //homeNC.tabBarItem.tag = 1000
        //homeNC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal), selectedImage: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal))
        
        let animationVC = HEAnimationVC()
        animationVC.title = "Animation"
        let animationNC = HENavigationController.init(rootViewController: animationVC)
        //animationNC.tabBarItem = UITabBarItem(title: "Animation", image: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal), selectedImage: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal))
        
        let layoutVC = HELayoutViewController()
        layoutVC.title = "Layout"
        let layoutNC = HENavigationController.init(rootViewController: layoutVC)
        //layoutNC.tabBarItem = UITabBarItem(title: "Layout", image: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal), selectedImage: UIImage(named: "")?.withRenderingMode(UIImage.RenderingMode.alwaysOriginal))
        
        self.viewControllers = [homeNC, animationNC, layoutNC]
    }
}

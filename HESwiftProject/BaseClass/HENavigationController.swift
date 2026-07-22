//
//  HENavigationController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HENavigationController: UINavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = .white
        self.delegate = self
        if self.responds(to: #selector(getter: interactivePopGestureRecognizer)) {
            self.interactivePopGestureRecognizer?.delegate = self
        }
        //self.modalPresentationStyle = .fullScreen
        setupNavigationBar()
    }
    
    //实现该方法，每个viewController重写preferredStatusBarStyle即可控制各自界面的statusBarStyle
    override var childForStatusBarStyle: UIViewController? {
        return self.topViewController
    }
    
    override var childForStatusBarHidden: UIViewController? {
        return self.topViewController
    }

    override var shouldAutorotate: Bool {
        if let topViewController = self.topViewController {
            return topViewController.shouldAutorotate
        } else {
            return super.shouldAutorotate
        }
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if let topViewController = self.topViewController {
            return topViewController.supportedInterfaceOrientations
        } else {
            return super.supportedInterfaceOrientations
        }
    }
    
    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        //从navigationController根视图控制器push到子控制器时自动隐藏底部tabBar
        if self.children.count > 0 {
            viewController.hidesBottomBarWhenPushed = true
        }
        super.pushViewController(viewController, animated: true)
    }
    
    
    //MARK: - Setup UI
    private func setupNavigationBar() {
        let titleTextAttributes: [NSAttributedString.Key : Any] = [NSAttributedString.Key.foregroundColor: UIColor.cyan, NSAttributedString.Key.font: UIFont.systemFont(ofSize: 18, weight: .medium)]
        
        if #available(iOS 15.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.backgroundColor = .white
            appearance.titleTextAttributes = titleTextAttributes
            // 设置导航栏底部线条颜色
            //appearance.shadowColor = .clear
            self.navigationBar.standardAppearance = appearance
            
            let scrollEdgeAppearance = UINavigationBarAppearance()
            scrollEdgeAppearance.backgroundColor = .white
            scrollEdgeAppearance.shadowColor = .clear
            scrollEdgeAppearance.titleTextAttributes = titleTextAttributes
            self.navigationBar.scrollEdgeAppearance = scrollEdgeAppearance
        } else {
            self.navigationBar.barTintColor = .white//设置导航栏背景颜色
            self.navigationBar.titleTextAttributes = titleTextAttributes
            //self.navigationBar.shadowImage = UIImage.init(named: "")//设置导航栏底部线条
        }
    }
}

extension HENavigationController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        
        if let heViewController = viewController as? HEViewController {
            //设置是否隐藏导航条
            if heViewController.isHideNavigationBar {
                navigationController.setNavigationBarHidden(true, animated: true)
            } else {
                if navigationController.isNavigationBarHidden {
                    navigationController.setNavigationBarHidden(false, animated: true)
                }
            }
            
            //设置是否隐藏导航条底部线条
            if !navigationController.isNavigationBarHidden && navigationController.navigationBar.subviews.count > 0 && (navigationController.navigationBar.subviews.first?.subviews.count ?? 0) > 0 {
                let bottomLine = navigationController.navigationBar.subviews.first?.subviews.first
                if heViewController.isHideNavigationBottomLine {
                    bottomLine?.isHidden = true
                } else {
                    bottomLine?.isHidden = false
                }
            }
        }
    }
}

extension HENavigationController: UIGestureRecognizerDelegate {
    // 什么时候调用：每次触发手势之前都会询问下代理，是否触发。
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        // 禁止导航控制器的根视图上的pop手势，否则会有崩溃
        if self.children.count == 1 {
            if gestureRecognizer == self.interactivePopGestureRecognizer {
                return false
            }
        }
        return true
    }
}

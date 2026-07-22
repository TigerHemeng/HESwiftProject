//
//  HEViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2020/7/15.
//  Copyright © 2020 hemeng. All rights reserved.
//

import UIKit

class HEViewController: UIViewController {
    @objc open var isHideNavigationBar = false
    @objc open var isHideNavigationBottomLine = false

    
    //MARK: - Cycle
    override func viewDidLoad() {
        super.viewDidLoad()

        self.edgesForExtendedLayout = UIRectEdge.init(rawValue: 0)//UIRectEdgeNone
        self.view.backgroundColor = .white
        setupNavBarBackButton(image: "btn_white_back_black_n", highlightedImage: "btn_white_back_black_p", action: #selector(clickedDefaultBackButtonAction))
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // 这里可以准确获取所有view的frame
    }
    
    deinit {
        debugPrint("销毁了 \(NSStringFromClass(self.classForCoder))")
    }
    
    // MARK: - StatusBar & RotateOrientation
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }
    
    override var prefersStatusBarHidden: Bool {
        return false
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    override var shouldAutorotate: Bool {
        return false
    }
    
    // MARK: - NavBar
    func removeNavBarBackButton() {
        self.navigationItem.leftBarButtonItem = nil
    }
    
    func setupNavBarBackButton(image: String?, highlightedImage: String?, action: Selector) {
        // 以iOS 15版本为例，设置的leftBarButtonItem默认为距离屏幕左边距16，buttonSize 44
        
        let backButton = UIButton.init(type: .custom)
        // backButton.frame可以不设置，默认 size = 44.0
        backButton.frame = CGRect.init(x: 0, y: 0, width: 44, height: 44)
        backButton.setImage(image == nil ? nil : HEImage(named: image!), for: .normal)
        backButton.setImage(highlightedImage == nil ? nil : HEImage(named: highlightedImage!), for: .highlighted)
        // 按钮图标左移16px
        backButton.imageEdgeInsets = UIEdgeInsets.init(top: 0, left: -16, bottom: 0, right: 16)
        backButton.addTarget(self, action: action, for: .touchUpInside)
        self.navigationItem.leftBarButtonItem = UIBarButtonItem.init(customView: backButton)
    }
    
    @objc func clickedDefaultBackButtonAction(_ sender: UIButton?) {
        if let navigationController = self.navigationController {
            if navigationController.viewControllers.count > 1 {
                navigationController.popViewController(animated: true)
            } else if let _ = navigationController.presentingViewController {
                navigationController.dismiss(animated: true, completion: nil)
            }
        } else if let _ = self.presentingViewController {
            self.dismiss(animated: true, completion: nil)
        }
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

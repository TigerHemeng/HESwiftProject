//
//  NestedScrollViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/8.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class NestedScrollViewController: HEViewController {
    let nestedScrollView = NestedScrollView.init(frame: CGRect(x: 0, y: 0, width: kScreenWidth, height: kScreenHeight - kNavBarHeight))
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.nestedScrollView.contentSize = CGSize.init(width: kScreenWidth, height: kScreenHeight - kNavBarHeight + 200)
        self.view.addSubview(self.nestedScrollView)
        self.nestedScrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

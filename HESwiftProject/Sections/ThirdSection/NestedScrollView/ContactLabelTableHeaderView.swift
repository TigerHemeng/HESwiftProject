//
//  ContactLabelTableHeaderView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class ContactLabelTableHeaderView: UIView {
    private let textLabel = UILabel()
    private var closeBlock: (() -> Void)?
    
    init(frame: CGRect, text: String, closeBlock: @escaping (() -> Void)) {
        super.init(frame: frame)
        
        self.closeBlock = closeBlock
        
        self.textLabel.text = text
        self.addSubview(self.textLabel)
        self.textLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
        }
        
        let button = UIButton(type: .custom)
        button.backgroundColor = .red
        button.contentEdgeInsets = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)
        button.addTarget(self, action: #selector(closeAction), for: .touchUpInside)
        self.addSubview(button)
        button.snp.makeConstraints { make in
            make.trailing.equalTo(-10)
            make.size.equalTo(24)
            make.centerY.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updatePresentationData() {
        self.backgroundColor = .blue.withAlphaComponent(0.3)
        
        self.textLabel.textColor = .blue
        self.textLabel.font = UIFont.systemFont(ofSize: 14)
    }
    
    @objc private func closeAction() {
        self.closeBlock?()
    }
}

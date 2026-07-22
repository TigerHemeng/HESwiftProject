//
//  ContactSortedHeaderView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class ContactSortedHeaderView: UITableViewHeaderFooterView {
    private(set) lazy var titleLabel = UILabel()
    private lazy var iconImageView = UIImageView()
    var tapBlock: (() -> Void)?
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        
        self.contentView.addSubview(self.titleLabel)
        self.titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
        }
        
        self.iconImageView.backgroundColor = .red
        self.contentView.addSubview(self.iconImageView)
        self.iconImageView.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.centerY.equalToSuperview()
            make.size.equalTo(14)
        }
        
        let tapGes = UITapGestureRecognizer(target: self, action: #selector(tapAction))
        self.addGestureRecognizer(tapGes)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func tapAction() {
        self.tapBlock?()
    }
    
    func updatePresentationData() {
        self.contentView.backgroundColor = .white
        self.titleLabel.textColor = .black
        self.titleLabel.font = UIFont.systemFont(ofSize: 14)
    }
}

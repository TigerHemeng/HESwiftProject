//
//  ContactLabelHeaderView.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/8.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

protocol ContactLabelHeaderViewDelegate: NSObjectProtocol {
    func headerView(_ headerView: ContactLabelHeaderView, foldOrUnfoldSection section: Int)
    func headerViewShowManageLablAlert(_ headerView: ContactLabelHeaderView)
}

class ContactLabelHeaderView: UITableViewHeaderFooterView {
    weak var delegate: ContactLabelHeaderViewDelegate?
    var section: Int = 0
    
    private lazy var iconImageView = UIImageView()
    private(set) lazy var titleLabel = UILabel()
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
                
        self.contentView.addSubview(self.iconImageView)
        self.iconImageView.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(20)
        }
        
        self.contentView.addSubview(self.titleLabel)
        self.titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(self.iconImageView.snp.trailing).offset(4)
            make.centerY.equalToSuperview()
        }
        
        let tapGes = UITapGestureRecognizer(target: self, action: #selector(tapAction))
        self.addGestureRecognizer(tapGes)
        
        let longPressGes = UILongPressGestureRecognizer(target: self, action: #selector(longPressAction))
        self.addGestureRecognizer(longPressGes)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func tapAction() {
        self.delegate?.headerView(self, foldOrUnfoldSection: self.section)
    }
    
    @objc private func longPressAction() {
        self.delegate?.headerViewShowManageLablAlert(self)
    }
    
    func updatePresentationData() {
        self.contentView.backgroundColor = .white
        self.iconImageView.backgroundColor = .red
        self.titleLabel.textColor = .black
        self.titleLabel.font = UIFont.systemFont(ofSize: 14)
    }
}

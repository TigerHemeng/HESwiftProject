//
//  ContactLabelTableViewCell.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class ContactLabelTableViewCell: UITableViewCell {
    private lazy var checkboxImageView = UIImageView()
    private lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 19
        imageView.layer.masksToBounds = true
        return imageView
    }()
    private lazy var titleLabel = UILabel()
    
    var longPressBlock: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        self.contentView.addSubview(self.checkboxImageView)
        self.checkboxImageView.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.width.height.equalTo(22)
            make.centerY.equalToSuperview()
        }
        
        self.contentView.addSubview(self.avatarImageView)
        self.avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(self.checkboxImageView.snp.trailing).offset(11)
            make.size.equalTo(38)
            make.centerY.equalToSuperview()
        }
        
        self.contentView.addSubview(self.titleLabel)
        self.titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(self.avatarImageView.snp.trailing).offset(11)
            make.centerY.equalToSuperview()
        }
        
        let longPressGes = UILongPressGestureRecognizer(target: self, action: #selector(longPressAction))
        self.contentView.addGestureRecognizer(longPressGes)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configCell(text: String, availableCheckbox: Bool, selected: Bool) {
        self.titleLabel.text = text
        self.avatarImageView.backgroundColor = .red
        if availableCheckbox {
            self.checkboxImageView.snp.updateConstraints { make in
                make.width.equalTo(22)
            }
            self.avatarImageView.snp.updateConstraints { make in
                make.leading.equalTo(self.checkboxImageView.snp.trailing).offset(11)
            }
            
            self.checkboxImageView.backgroundColor = selected ? .red : .red.withAlphaComponent(0.3)
        } else {
            self.checkboxImageView.snp.updateConstraints { make in
                make.width.equalTo(0)
            }
            self.avatarImageView.snp.updateConstraints { make in
                make.leading.equalTo(self.checkboxImageView.snp.trailing).offset(0)
            }
        }
    }
    
    func updatePresentationData() {
        self.contentView.backgroundColor = .white
        self.titleLabel.textColor = .black
        self.titleLabel.font = UIFont.systemFont(ofSize: 14)
    }
    
    @objc private func longPressAction() {
        self.longPressBlock?()
    }
}

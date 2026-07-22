//
//  ContactTableViewCell.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/5/9.
//  Copyright © 2024 hemeng. All rights reserved.
//

import UIKit

class ContactTableViewCell: UITableViewCell {
    private lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 19
        imageView.layer.masksToBounds = true
        return imageView
    }()
    private lazy var titleLabel = UILabel()
    private lazy var timeLabel = UILabel()
    
    var longPressBlock: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        self.contentView.addSubview(self.avatarImageView)
        self.avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.size.equalTo(38)
            make.centerY.equalToSuperview()
        }
        
        self.contentView.addSubview(self.titleLabel)
        self.titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(self.avatarImageView.snp.trailing).offset(11)
            make.top.equalTo(self.avatarImageView).offset(-2)
            make.height.equalTo(24)
        }
        
        self.contentView.addSubview(self.timeLabel)
        self.timeLabel.snp.makeConstraints { make in
            make.leading.equalTo(self.titleLabel)
            make.top.equalTo(self.titleLabel.snp.bottom)
            make.height.equalTo(18)
        }
        
        let longPressGes = UILongPressGestureRecognizer(target: self, action: #selector(longPressAction))
        self.contentView.addGestureRecognizer(longPressGes)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configCell(title: String) {
        self.avatarImageView.backgroundColor = .red
        self.titleLabel.text = title
        self.timeLabel.text = "不久前上线"
    }
    
    func updatePresentationData() {
        self.contentView.backgroundColor = .white
        
        self.titleLabel.textColor = .black
        self.titleLabel.font = UIFont.systemFont(ofSize: 14)
        
        self.timeLabel.textColor = .lightGray
        self.timeLabel.font = UIFont.systemFont(ofSize: 14)
    }

    @objc private func longPressAction() {
        
    }
}

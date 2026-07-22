//
//  Reusable.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/2/4.
//  Copyright © 2024 hemeng. All rights reserved.
//

import Foundation
import UIKit

public protocol Reusable {
    static var reuseId: String { get }
}

extension Reusable {
    public static var reuseId: String {
        return String(describing: self)
    }
}

extension UICollectionReusableView: Reusable {}
extension UITableViewCell: Reusable {}
extension UITableViewHeaderFooterView: Reusable {}

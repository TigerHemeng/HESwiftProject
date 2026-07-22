//
//  UITableView+Reusable.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/2/4.
//  Copyright © 2024 hemeng. All rights reserved.
//

import Foundation
import UIKit

extension UITableView {

    public final func register<T: UITableViewCell>(cellType: T.Type) {
        register(cellType.self, forCellReuseIdentifier: cellType.reuseId)
    }

    public final func dequeueReusableCell<T: UITableViewCell>(for indexPath: IndexPath, cellType: T.Type = T.self) -> T {
        guard let cell = self.dequeueReusableCell(withIdentifier: cellType.reuseId, for: indexPath) as? T else {
            fatalError("未注册TableViewCell!")
        }
        return cell
    }

    public final func register<T: UITableViewHeaderFooterView>(headerFooterViewType: T.Type) {
        register(headerFooterViewType.self, forHeaderFooterViewReuseIdentifier: headerFooterViewType.reuseId)
    }

    public final func dequeueReusableHeaderFooterView<T: UITableViewHeaderFooterView>(_ viewType: T.Type = T.self) -> T? {
        guard let view = self.dequeueReusableHeaderFooterView(withIdentifier: viewType.reuseId) as? T? else {
            fatalError("未注册Header / Footer!")
        }
        return view
    }

}

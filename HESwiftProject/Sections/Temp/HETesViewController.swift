//
//  HETesViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2021/8/2.
//  Copyright © 2021 hemeng. All rights reserved.
//

import UIKit

class HETesViewController: HEViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let str1 = "https://lh3.googleusercontent.com/a/ACg8ocKGa8rg4YvkniIXf8KwHvrvTEH58Ve0S7czLxxlghXN=s96-c"
        let str2 = "http://graph.facebook.com/3653871714889965/picture?type=large"
        let imageView = UIImageView.init(frame: CGRect(x: 100, y: 100, width: 100, height: 100))
        imageView.backgroundColor = UIColor.red
        self.view.addSubview(imageView)
        let time = CFAbsoluteTimeGetCurrent()
        imageView.kf.setImage(with: URL.init(string: str1)) { receivedSize, totalSize in
            debugPrint("receivedSize = \(receivedSize), totalSize = \(totalSize)")
        } completionHandler: { /*Result<RetrieveImageResult, KingfisherError>*/result in
            debugPrint("result = \(result)")
            debugPrint("cost time = \(CFAbsoluteTimeGetCurrent() - time)")
        }
        
        let imageView2 = UIImageView.init(frame: CGRect(x: 100, y: 300, width: 100, height: 100))
        imageView2.backgroundColor = UIColor.red
        self.view.addSubview(imageView2)
        imageView2.kf.setImage(with: URL.init(string: str2)) { receivedSize, totalSize in
            debugPrint("receivedSize = \(receivedSize), totalSize = \(totalSize)")
        } completionHandler: { /*Result<RetrieveImageResult, KingfisherError>*/result in
            debugPrint("result = \(result)")
            debugPrint("cost time = \(CFAbsoluteTimeGetCurrent() - time)")
        }
        /*
         "error = Optional(Kingfisher.KingfisherError.responseError(reason: Kingfisher.KingfisherError.ResponseErrorReason.URLSessionError(error: Error Domain=NSURLErrorDomain Code=-1001 \"The request timed out.\" UserInfo={_kCFStreamErrorCodeKey=-2102, NSUnderlyingError=0x280da7210 {Error Domain=kCFErrorDomainCFNetwork Code=-1001 \"(null)\" UserInfo={_kCFStreamErrorCodeKey=-2102, _kCFStreamErrorDomainKey=4}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <A670DBCF-8E83-4765-BA22-CF9C010FF97D>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(\n    \"LocalDataTask <A670DBCF-8E83-4765-BA22-CF9C010FF97D>.<1>\"\n), NSLocalizedDescription=The request timed out., NSErrorFailingURLStringKey=https://lh3.googleusercontent.com/a/ACg8ocKUACKQL5gTK5ox6lBUasu4vnK5HGQOCBXiOM1yjFit=s96-c, NSErrorFailingURLKey=https://lh3.googleusercontent.com/a/ACg8ocKUACKQL5gTK5ox6lBUasu4vnK5HGQOCBXiOM1yjFit=s96-c, _kCFStreamErrorDomainKey=4}))), imageUrl = nil"
         */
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

//
//  HERequestAccessUtils.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/8.
//  Copyright © 2023 hemeng. All rights reserved.
//

import Foundation
import Photos

public class HERequestAccessUtils: NSObject {
    /// 相册权限
    public static func requestLibraryAccess(handler: @escaping (Bool) -> Void) {
        let status = PHPhotoLibrary.authorizationStatus()
        if status == .notDetermined {
            PHPhotoLibrary.requestAuthorization { status in
                DispatchQueue.main.async {
                    handler((status == .restricted || status == .denied) ? false : true)
                }
            }
        } else if status == .restricted || status == .denied {
            DispatchQueue.main.async {
                handler(false)
            }
        } else {
            DispatchQueue.main.async {
                handler(true)
            }
        }
    }
    
    /// 相机权限
    public static func requestCameraAccess(handler: @escaping (Bool) -> Void) {
        AVCaptureDevice.requestAccess(for: AVMediaType.video) { (granted) in
            DispatchQueue.main.async {
                handler(granted)
            }
        }
    }
    
    /// 是否有访问麦克风的权限
    public static func requestMicAccess(handler: @escaping (Bool) -> Void) {
        let micAuthorStatus = AVCaptureDevice.authorizationStatus(for: AVMediaType.audio)
        switch micAuthorStatus {
        case .authorized:
            handler(true)
        case .notDetermined: //还没弹过权限弹框
            AVCaptureDevice.requestAccess(for: AVMediaType.audio) { (granted) in
                DispatchQueue.main.async {
                    handler(granted)
                }
            }
        case .restricted: //无权限
            handler(false)
        case .denied: //拒绝
            handler(false)
        default:
            break
        }
    }
}

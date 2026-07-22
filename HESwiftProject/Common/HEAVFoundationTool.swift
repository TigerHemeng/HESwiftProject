//
//  HEAVFoundationTool.swift
//  HESwiftProject
//
//  Created by HeMeng on 2024/1/3.
//  Copyright © 2024 hemeng. All rights reserved.
//

import AVFoundation
typealias AudioCompositionCompletionBlock = (_ audioPath: String?, _ error: Error?) -> Void
class HEAVFoundationTool: NSObject {
    static func compositionAudios(_ audios: [String], completion: @escaping AudioCompositionCompletionBlock) {
        let mixComposition = AVMutableComposition.init()
        for audio in audios {
            guard let path = Bundle.main.path(forResource: audio, ofType: nil) else { continue }
            let asset = AVAsset.init(url: URL.init(fileURLWithPath: path))
            //音频资源轨道
            guard let assetAudioTrack = asset.tracks(withMediaType: .audio).first else { continue }
            let compositionAudioTrack = mixComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
            do {
                try compositionAudioTrack?.insertTimeRange(CMTimeRange(start: .zero, duration: asset.duration), of: assetAudioTrack, at: .zero)
            } catch let error {
                HELog("AVAssetExportSession compositionTrackInsertAsset error = \(error)")
            }
        }
        
        let outputPath = NSTemporaryDirectory().appending("compositionAudio.mp4")
        if FileManager.default.fileExists(atPath: outputPath) {
            try? FileManager.default.removeItem(atPath: outputPath)
        }
        
        guard let _assetExportSession = AVAssetExportSession.init(asset: mixComposition, presetName: AVAssetExportPresetAppleM4A) else {
            HELog("AVAssetExportSession init fail")
            return
        }
        _assetExportSession.outputFileType = .m4a
        _assetExportSession.outputURL = URL.init(fileURLWithPath: outputPath)
        //输出文件是否网络优化
        _assetExportSession.shouldOptimizeForNetworkUse = true
        _assetExportSession.exportAsynchronously {
            if _assetExportSession.status != .exporting {
                HELog("AVAssetExportSession exportEnd status = \(_assetExportSession.status)")
            }
                
            if _assetExportSession.status == .completed {
                HELog("AVAssetExportSession outputPath = \(outputPath)")
                completion(outputPath, nil)
            } else if _assetExportSession.status == .exporting {
                // _assetExportSession.progress
            } else if _assetExportSession.status == .failed {
                completion(nil, _assetExportSession.error)
            }
        }
    }
}

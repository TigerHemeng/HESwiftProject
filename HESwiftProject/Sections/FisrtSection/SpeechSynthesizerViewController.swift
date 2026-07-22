//
//  SpeechSynthesizerViewController.swift
//  HESwiftProject
//
//  Created by HeMeng on 2023/12/1.
//  Copyright © 2023 hemeng. All rights reserved.
//

import UIKit
import AVFoundation

// 参考：https://juejin.cn/post/7082322297133989901
class SpeechSynthesizerViewController: HEViewController {
    private let syntesizer = AVSpeechSynthesizer()

    override func viewDidLoad() {
        super.viewDidLoad()

        let button = UIButton.init(type: .custom)
        button.frame = CGRect.init(x: 100, y: 100, width: 100, height: 100)
        button.setTitle("play", for: .normal)
        button.setTitleColor(.red, for: .normal)
        button.addTarget(self, action: #selector(play), for: .touchUpInside)
        self.view.addSubview(button)
        
        let allVoices = AVSpeechSynthesisVoice.speechVoices() //获取多种发音
        debugPrint("allVoices = \(allVoices)")
    }
    
    
    @objc func play() {
        let string = "hello world"//"الحفلة"
        // 设置将要语音的文字
        let utterance = AVSpeechUtterance(string: string)
        // 语音的速度
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        // 调整话语音调，范围0.5(低音调) - 2.0(高音调)
        utterance.pitchMultiplier = 1.0
        // 播放下一句前暂停，可以让语言看起来不那么不自然
        utterance.postUtteranceDelay = 0.1
        // 上一句播放完暂停
        utterance.preUtteranceDelay = 0.1
        // 音量
        utterance.volume = 1.0
        // 开始朗读
        syntesizer.speak(utterance)
    }
    
    func pause(_ sender: UIButton) {
        // 暂停朗读
        syntesizer.pauseSpeaking(at: .immediate)
    }
    
    func continuePlay(_ sender: UIButton) {
        // 继续朗读
        syntesizer.continueSpeaking()
    }
    
    func stopPlay(_ sender: UIButton) {
        // 停止之后，继续是无法继续播放的，因为不是暂停
        syntesizer.stopSpeaking(at: .immediate)
    }

}

extension SpeechSynthesizerViewController: AVSpeechSynthesizerDelegate {
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        print("开始")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
         print("完成")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
         print("暂停")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
         print("继续")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        print("停止")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        print("阅读过程中")
    }

}

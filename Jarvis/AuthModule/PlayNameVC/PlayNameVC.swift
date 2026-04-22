//
//  PlayNameVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit
import AVFoundation

class PlayNameVC: UIViewController,AVSpeechSynthesizerDelegate {

    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var nameLbl: UILabel!
    let synthesizer = AVSpeechSynthesizer()
    var namePronounciationVM:NamePronounciationVM?

    var updateName = String()
    override func viewDidLoad() {
        super.viewDidLoad()
        self.nameLbl.text = self.updateName
        self.nameLbl.textColor = .white
        synthesizer.delegate = self
        btnPlay.setImage(UIImage(named: "play"), for: .normal)
        self.namePronounciationVM = NamePronounciationVM(observer: self)
    }

    @IBAction func playBtn(_ sender: Any) {
        if btnPlay.image(for: .normal) == UIImage(named: "play"){
            btnPlay.setImage(UIImage(named: "sound"), for: .normal)
            speakText(self.updateName)
        }
        else{
            btnPlay.setImage(UIImage(named: "play"), for: .normal)
        }
    }
    
    func speakText(_ text: String) {
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = 0.5
        synthesizer.speak(utterance)
        }
    @IBAction func sortedBtn(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func perfectBtn(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.namePronounciationVM?.onBoardingPronounciationStepApi()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            btnPlay.setImage(UIImage(named: "play"), for: .normal)
        }
}

extension PlayNameVC:NamePronounciationProtocol{
    func onBoardingSuccess() {
        let vc = SetUpFeature()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tokeNil() {
        self.sceneDelegate?.setRoot()
    }
}

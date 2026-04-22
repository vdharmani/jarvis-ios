//
//  NamePronounciationVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit
import AVFoundation

class NamePronounciationVC: UIViewController,AVSpeechSynthesizerDelegate {
    @IBOutlet weak var lblNameAction: UILabel!
    @IBOutlet weak var btnPlay: UIButton!
    let synthesizer = AVSpeechSynthesizer()
    var updateName = String()
    var namePronounciationVM:NamePronounciationVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.lblNameAction.text = updateName
        btnPlay.setImage(UIImage(named: "play"), for: .normal)
        synthesizer.delegate = self
        self.namePronounciationVM = NamePronounciationVM(observer: self)
    }
    @IBAction func btnPlayAction(_ sender: Any) {
        if btnPlay.image(for: .normal) == UIImage(named: "play"){
            btnPlay.setImage(UIImage(named: "sound"), for: .normal)
            speakText(lblNameAction.text ?? "Hello")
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
    
    @IBAction func btnSkipAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.namePronounciationVM?.onBoardingPronounciationStepApi()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        btnPlay.setImage(UIImage(named: "play"), for: .normal)
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}


extension NamePronounciationVC:NamePronounciationProtocol{
    func onBoardingSuccess() {
        let vc = OptionsVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tokeNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

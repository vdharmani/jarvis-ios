//
//  TalkJarvisVC.swift
//  Jarvis
//
//  Created by dr mac on 01/02/25.
//

import UIKit

class TalkJarvisVC: UIViewController {

    @IBOutlet weak var learnLbl: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        setupLabel()
//        JarvisVoiceManager.shared.delegate = self
//        JarvisVoiceManager.shared.requestPermissions { granted in
//        if granted {
//        JarvisVoiceManager.shared.startListening()
//                 } else {
//        print("Mic or speech permission denied.")
//                 }
//             }
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    


    func setupLabel() {
        let fullText = "To get started, allow Jarvis to access your microphone and location. Learn More"
        let attributedString = NSMutableAttributedString(string: fullText)
        attributedString.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 0, length: fullText.count))

        // Range for "Learn More"
        if let range = fullText.range(of: "Learn More") {
            let nsRange = NSRange(range, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: #colorLiteral(red: 0.878, green: 0.105, blue: 0.145, alpha: 1), range: nsRange) // Red color
//            attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: nsRange) // Underline
        }
        
        learnLbl.attributedText = attributedString
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleLearnMoreTap))
        learnLbl.addGestureRecognizer(tapGesture)
        
    }
    @objc func handleLearnMoreTap() {
          print("Learn More tapped!")
      }
    
    @IBAction func btnContinue(_ sender: Any) {
        let vc = SelectLanguageVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

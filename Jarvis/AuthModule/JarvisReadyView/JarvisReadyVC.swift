//
//  JarvisReadyVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class JarvisReadyVC: UIViewController {
   
    var jarvisReadyVM:JarvisReadyVM?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.jarvisReadyVM = JarvisReadyVM(observer: self)

    }
    
    @IBAction func btnDoneAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.jarvisReadyVM?.onBoardingStepApi()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
}

extension JarvisReadyVC:JarvisReadyProtocol{
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func OnboardigSuccess() {
        self.sceneDelegate?.setRoot()
    }
}

//
//  FitnessDisableVC.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class FitnessDisableVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.hidesBottomBarWhenPushed = true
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
    


    @IBAction func btnCancel(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)

    }
    @IBAction func btnDisable(_ sender: Any) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    

}

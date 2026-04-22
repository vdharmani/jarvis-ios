//
//  AllowNotificationVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class AllowNotificationVC: UIViewController {
    var allowNotificationVM:AllowNotificationVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        self.allowNotificationVM = AllowNotificationVM(observer: self)
    }

    @IBAction func btnLearnMoreAction(_ sender: Any) {
    }
    
    @IBAction func btnYesAction(_ sender: Any) {
        self.allowNotificationVM?.allowNotification(allow: "1")
//        let vc = AddFamilyProfileVC()
//        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnNoAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.allowNotificationVM?.allowNotification(allow: "0")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
//        let vc = AddFamilyProfileVC()
//        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension AllowNotificationVC:AllowNotificationProtocol{
    func OnboardigSuccess(allow: String) {
        if allow == "0"{
            let vc = AddFamilyProfileVC()
            self.navigationController?.pushViewController(vc, animated: true)
        }else if allow == "1"{
            let vc = AddFamilyProfileVC()
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
    
    
}

//
//  DeleteAccountVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class DeleteAccountVC: UIViewController {
    var deleteAccountVm:DeleteAccountVM?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.deleteAccountVm = DeleteAccountVM(observer: self)
    }

    //MARK: - Button Actions----
    
    @IBAction func btnYesAction(_ sender: Any) {
        self.dismiss(animated: true) {
            self.deleteAccountVm?.deleteAccountApi()
        }
    }
    
    @IBAction func btnNoAction(_ sender: Any) {
        self.dismiss(animated: false)
    }
    
}
//MARK: - Protocol Updates--------


extension DeleteAccountVC:DeleteProtocol{
    func deleteSuccess() {
        DataManager.token = nil
        DataManager.saveDailyGoals = false
        UserDefaults.standard.removeObject(forKey: "USER_EMAIL")
        UserDefaults.standard.removeObject(forKey: "USER_PASSWORD")
        UserDefaults.standard.synchronize()
        self.sceneDelegate?.setRoot()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

//
//  LogoutVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class LogoutVC: UIViewController {
    var logoutVM:LogoutAccountVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.logoutVM = LogoutAccountVM(observer: self)
    }
    
 //MARK: - Button Actions ----
    
    @IBAction func btnYesAction(_ sender: Any) {
        self.dismiss(animated: true) {
            self.logoutVM?.logoutApi()
        }
    }
    
    @IBAction func btnNoAction(_ sender: Any) {
        self.dismiss(animated: false)
    }
}
//MARK: -Protcol API ----


extension LogoutVC:LogoutProtocol{
    func logoutSuccess() {
        DataManager.saveDailyGoals = false
        DataManager.token = nil
        self.sceneDelegate?.setRoot()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

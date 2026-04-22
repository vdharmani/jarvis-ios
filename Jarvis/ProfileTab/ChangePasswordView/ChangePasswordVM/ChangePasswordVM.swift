//
//  ChangePasswordVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 25/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol ChangePasswordProtocol{
    func changePasswordSuccess()
    func tokenNil()
}

class ChangePasswordVM{
    var observer:ChangePasswordProtocol?
    init(observer: ChangePasswordProtocol?) {
        self.observer = observer
    }
    
    func changePasswordApi(oldPasswrd:String,newPaswrd:String,confirmPaswrd:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.old_password = oldPasswrd
                    signModel.password = newPaswrd
                    signModel.password_confirmation = confirmPaswrd
                    SVProgressHUD.show()
                    UserApiModel().changePassword(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ChangePasswordModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.changePasswordSuccess()
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 403 || userModel?.code == 401{
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }
                            }

                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection )

                }
            }
                }
    }
}
struct ChangePasswordModel: Codable {
    var code, status: Int?
    var message: String?
    var data: String?
}

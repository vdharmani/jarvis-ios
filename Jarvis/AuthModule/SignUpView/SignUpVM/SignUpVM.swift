//
//  SignUpVM.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol SignUpProtocol {
    func signUpSuccess()
//    func tokenNil()
//    func updateNetworkStatus()

}

class SignUpVM{
    var observer:SignUpProtocol?
    init(observer: SignUpProtocol?) {
        self.observer = observer
    }
    
    func signUpApi(firstName:String,lastName:String,email:String,password:String,confirmPassword:String,phoneNumber:String,countryCode:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                 var signModel = SignupModel()
                    signModel.first_name = firstName
                    signModel.last_name = lastName
                    signModel.email = email
                    signModel.country_code = countryCode
                    signModel.phone_no = phoneNumber
                    signModel.device_type = "2"
                    signModel.device_token = DataManager.deviceToken ?? ""
                    signModel.password = password
                    signModel.password_confirmation = confirmPassword
                    SVProgressHUD.show()
                    UserApiModel().signUpApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(SignUpModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.signUpSuccess()
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 400 {
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else {
//                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }
                            }

                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)

                }
            }
        }
    }
}

//
//  ForgotPasswordVM.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD
protocol ForgotProtoCol {
    func forgotSuccess()
    func tokenNil()
}
class ForgotVM{
    var observer: ForgotProtoCol?
    init(observer: ForgotProtoCol?) {
        self.observer = observer
    }
    
    func forgotApi(email:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signupModel = SignupModel()
                    signupModel.email = email
                    SVProgressHUD.show()
                    UserApiModel().userForgotPassword(model: signupModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ApiResponseModel<ForgotPasswordModel>.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.forgotSuccess()
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 403 {
                                    self.observer?.tokenNil()

                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")

                                }

                            }

                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection ?? "")

                }
            }
                }
    }
}

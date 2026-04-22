//
//  LoginVM.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD
protocol LoginProtocol {
    func loginSuccess()
    func tokenNil()
    func appleLoginSuccess()
}

class LoginVM{
    var observer: LoginProtocol?
    var loginData:LoginData?
    var appleLogin:AppleLoginData?
    var token : String?
    var onBoradData:OnboardingData?
    init(observer: LoginProtocol?) {
        self.observer = observer
    }
    //MARK: Login APi----
    func loginApi(email: String, password: String) {
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking {
                    var signModel = SignupModel()
                    signModel.email = email
                    signModel.password = password
                    signModel.device_type = "2"
                    signModel.device_token = DataManager.deviceToken ?? ""
                    SVProgressHUD.show()
                    UserApiModel().userLogin(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            print("Raw API Response: \(jsonResponse)")
                            do {
                                let parsedData = try JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted)
                                let userModel = try JSONDecoder().decode(LoginModel.self, from: parsedData)
                                print("Decoded User Model: \(userModel)")
                                let status = userModel.code ?? 0
                                if status == 200 {
                                    let loginData = userModel.data
                                    self.loginData = loginData
                                    self.token = userModel.authToken ?? ""
                                    DataManager.token = userModel.authToken ?? ""
                                    self.onBoradData = userModel.onboardingData
                                    self.observer?.loginSuccess()
                                } else if status == 403 {
                                    self.observer?.tokenNil()
                                } else {
                                    NotificationAlert.notificationAlert(titles: userModel.message ?? "An error occurred")
                                }
                                
                            } catch {
                                print("Error decoding the response: \(error)")
                                NotificationAlert.notificationAlert(titles: "Failed to process the response. Please try again.")
                            }
                        } else {
                            print("API Response is nil.")
                            NotificationAlert.notificationAlert(titles: "No response from server.")
                        }
                    }
                } else {
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    
    //MARK:  AppleLogin Api
    func appleLoginApi(appleID:String,firstName:String,lastName:String,profileImage:Data,email:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signupModel = SignupModel()
                    signupModel.apple_id = appleID
                    signupModel.first_name = firstName
                    signupModel.last_name = lastName
                    signupModel.profile_image = profileImage
                    signupModel.email = email
                    signupModel.login_type = "2"
                    SVProgressHUD.show()
                    UserApiModel().appleLogin(model: signupModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AppleLoginModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    let appleData =  userModel?.data
                                    self.appleLogin = appleData
                                    self.token = userModel?.authToken
                                    DataManager.token = userModel?.authToken
                                    self.observer?.appleLoginSuccess()
                                }else if userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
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
    //MARK: GOOGLE LOGIN API--------------------------------------
    func googleLoginApi(dict:[String:Any]){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().googleLogin(model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AppleLoginModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    let appleData =  userModel?.data
                                    self.appleLogin = appleData
                                    self.token = userModel?.authToken
                                    DataManager.token = userModel?.authToken
                                    self.observer?.appleLoginSuccess()
                                }else if userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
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

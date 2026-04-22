//
//  PrivacySettingVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/11/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol PrivacySettingProtocol:AnyObject {
    func privacySuccess()
    func tokenNil()
    func listSuccess()
    
}

class PrivacySettingVM{
    weak var observer: PrivacySettingProtocol?
    var notifyData: NotiifcationSettingData?

    init(observer: PrivacySettingProtocol?) {
        self.observer = observer
    }
    
    func privacySettingApi(params: [String: Any]){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    UserApiModel().privacySettingApi(params: params) { response, error in
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(NotiifcationSettingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.notifyData = userModel?.data ?? NotiifcationSettingData()
                                    self.observer?.privacySuccess()
                                }else if userModel?.code == 403 || userModel?.code == 401{
                                    self.observer?.tokenNil()
                                }else {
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
    
    
    func getUserNotificationListApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    var signModel = SignupModel()
                    UserApiModel().getUserNotificationPreferenceList(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(NotiifcationSettingModel.self, from: parsedData)
                                if userModel?.code == 200{
                                    self.notifyData = userModel?.data ?? NotiifcationSettingData()
                                    self.observer?.listSuccess()
                                }else if userModel?.code == 403 || userModel?.code == 401 {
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

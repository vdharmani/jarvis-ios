//
//  NotificationSettingVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/11/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol NotificationSettingProtocol:AnyObject {
    func notifiSettingSuccess()
    func notificationListSuccess()
    func tokenNil()
}

class NotificationSettingVM{
    weak var observer:NotificationSettingProtocol?
    var data: NotiifcationSettingData?

    init(observer: NotificationSettingProtocol?) {
        self.observer = observer
    }
    
    func updateNotifiationSettingApi(params:[String:Any]){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().updateUserNotificationApi(params: params) { response, error in
                        SVProgressHUD.dismiss()

                        if let jsonResponse = response{

                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(NotiifcationSettingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.notifiSettingSuccess()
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
                                    self.data = userModel?.data ?? NotiifcationSettingData()
                                    self.observer?.notificationListSuccess()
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

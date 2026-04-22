//
//  AllowNotificationVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol AllowNotificationProtocol {
    func tokenNil()
    func OnboardigSuccess(allow:String)
}
    class AllowNotificationVM{
        var observer:AllowNotificationProtocol?
        init(observer: AllowNotificationProtocol?) {
            self.observer = observer
        }
        
        func allowNotification(allow:String){
            NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
                DispatchQueue.main.async {
                    if isInternetWorking{
                        var signModel = SignupModel()
                        signModel.step = "7"
                        signModel.is_detail_get = "0"
                        signModel.allow_notification = allow
                        SVProgressHUD.show()
                        UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                            SVProgressHUD.dismiss()
                            if let jsonResponse = response {
                                if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                    let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                    if userModel?.code == 200 {
                                        self.observer?.OnboardigSuccess(allow:allow)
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


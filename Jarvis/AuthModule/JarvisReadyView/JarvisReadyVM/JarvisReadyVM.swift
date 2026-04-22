//
//  JarvisReadyVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol JarvisReadyProtocol {
    func tokenNil()
    func OnboardigSuccess()
}


class JarvisReadyVM{
    var observer:JarvisReadyProtocol?
    init(observer: JarvisReadyProtocol? = nil) {
        self.observer = observer
    }
    
    func onBoardingStepApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "9"
                    signModel.is_detail_get = "0"
                    SVProgressHUD.show()
                    UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.OnboardigSuccess()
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

//
//  ProfileVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 24/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol ProfileProtocol {
    func profileSuccess()
    func tokenNil()
}

class ProfileVM{
    var observer: ProfileProtocol?
    init(observer: ProfileProtocol?) {
        self.observer = observer
    }
    func profileApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    UserApiModel().profileApi(model: signModel) { response, error in
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    DataManager.getUserData = userModel?.data
                                    self.observer?.profileSuccess()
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
}

//
//  VoiceIDVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol VoiceIdProtocol {
    func OnBaordingSuccess(remindLater:String)
    func tokenNil()
}

class VoiceIDVM{
    var observer:VoiceIdProtocol?
    init(observer: VoiceIdProtocol?) {
        self.observer = observer
    }
    
    func onbOardingStepApi(isRemindLater:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "4"
                    signModel.is_detail_get = "0"
                    signModel.remind_me_later = isRemindLater
                    SVProgressHUD.show()
                    UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.OnBaordingSuccess(remindLater: isRemindLater)
                                }else if userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }

                            }
                        }
                    }
                }
            }
            
        }
    }
}

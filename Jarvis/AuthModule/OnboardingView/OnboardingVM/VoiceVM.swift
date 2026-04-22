//
//  VoiceVM.swift
//  Jarvis
//
//  Created by dr mac on 18/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol VoiceProtocol {
    func loginSuccess()
    func tokenNil()
    func OnboardigSuccess()
}

class VoiceVM{
    var observer:VoiceProtocol?
    var voiceData = [VoiceOnboardingData]()
    init(observer: VoiceProtocol? = nil) {
        self.observer = observer
    }
//    voiceOnboardingAPi
    func voiceLoginApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalURl = Constant.baseUrl + ApiName.voiceOnboardingApi
                    UserApiModel().voiceOnboardingAPi(model: signModel, urls: finalURl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(ApiResponseModel<[VoiceOnboardingData]>.self, from: parsedData)
                            if userDict?.code == 200 {
                                self.voiceData = userDict?.data ?? []
                                self.observer?.loginSuccess()
                            }else if userDict?.code == 403 {
                                self.observer?.tokenNil()

                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")

                            }

                        }

                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection ?? "")

                }
            }
                }
    }
    
    func onBoardingStepApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "2"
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

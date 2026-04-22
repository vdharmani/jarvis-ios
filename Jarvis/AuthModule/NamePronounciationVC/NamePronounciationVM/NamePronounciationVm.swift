//
//  NamePronounciationVm.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol NamePronounciationProtocol {
    func onBoardingSuccess()
    func tokeNil()
}
class NamePronounciationVM{
    var observer:NamePronounciationProtocol?
    init(observer: NamePronounciationProtocol) {
        self.observer = observer
    }
    
    func onBoardingPronounciationStepApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "5"
                    signModel.is_detail_get = "0"
                    signModel.voice_setup_skip = "1"
                    SVProgressHUD.show()
                    UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                
                                if userModel?.code == 200 {
                                    self.observer?.onBoardingSuccess()
                                }else if userModel?.code == 403{
                                    self.observer?.tokeNil()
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

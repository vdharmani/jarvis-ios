//
//  AddFamilyProfileVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol AddFamilyProfileProtocol {
    func tokenNil()
    func OnboardigSuccess()
    func onBoardingDetails(details:[MembersProfile])
}


class AddFamilyProfileVM{
    var observer:AddFamilyProfileProtocol?
    var onboardingDataList: OnboardingData?

    init(observer: AddFamilyProfileProtocol? = nil) {
        self.observer = observer
    }
    
    func addFamilyOnBoardingListApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "8"
                    signModel.is_detail_get = "1"
//                    signModel.remind_me_later = addRemind
                    SVProgressHUD.show()
                    UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.onboardingDataList = userModel?.onboardingData ?? OnboardingData()
                                    self.observer?.onBoardingDetails(details:self.onboardingDataList?.membersProfile ?? [])
                                }else if userModel?.code == 403{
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
    
    func addFamilyOnBoardingApi(addRemind:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.step = "8"
                    signModel.is_detail_get = "0"
                    signModel.remind_me_later = addRemind
                    SVProgressHUD.show()
                    UserApiModel().onBoardingDataApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(OnBoardingModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.OnboardigSuccess()
                                }else if userModel?.code == 403{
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

//
//  EditProfileVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 25/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol EditProfileProtocol {
    func editSuccess()
    func tokenNil()
}

class EditProfileVM{
    var observer:EditProfileProtocol?
    init(observer: EditProfileProtocol? = nil) {
        self.observer = observer
    }

    func editProfileApi(fName:String,lName:String,ImgProfile:Data){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.first_name = fName
                    signModel.last_name = lName
                    signModel.profile_image = ImgProfile
                    SVProgressHUD.show()
                    UserApiModel().editProfileApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.editSuccess()
                                    NotificationAlert.notificationAlert(titles: "Profile updated successfully." )
                                }else if userModel?.code == 403 || userModel?.code == 401{
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "" )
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

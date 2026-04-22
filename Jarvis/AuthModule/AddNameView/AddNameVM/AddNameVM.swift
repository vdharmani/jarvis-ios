//
//  AddNameVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 20/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol AddNameProtcol {
    func addNameSuccess()
    func tokenNil()
}
class AddNameVM{
    var observer: AddNameProtcol?
    var addNameData:AddNameData?
    init(observer: AddNameProtcol?) {
        self.observer = observer
    }
    func addNameApi(fName:String,lName:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signupModel = SignupModel()
                    signupModel.first_name = fName
                    signupModel.last_name = lName
                    SVProgressHUD.show()
                    UserApiModel().addNameApi(model: signupModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AddNameModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.addNameData = userModel?.data
                                    self.observer?.addNameSuccess()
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

//
//  DeleteAccountVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 25/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol DeleteProtocol {
    func deleteSuccess()
    func tokenNil()
}

class DeleteAccountVM{
    var observer:DeleteProtocol?
    init(observer: DeleteProtocol?) {
        self.observer = observer
    }
    
    func deleteAccountApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    UserApiModel().deleteAccountApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                            let userModel = try? JSONDecoder().decode(LoginModel.self, from: parsedData)
                            if userModel?.code == 200 {
                            self.observer?.deleteSuccess()
                            NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 403 || userModel?.code == 401{
                            self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles:ConstantStringMsg.internetConnection)
                }
                }
                    
                }
    }
}

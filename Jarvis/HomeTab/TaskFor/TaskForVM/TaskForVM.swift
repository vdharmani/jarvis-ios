//
//  TaskForVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 01/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol TaskForProtocol {
    func updateTaskForSuccess()
    func tokenNil()
}

class TaskForVM{
    var observer: TaskForProtocol?
    var taskList = [TaskForData]()
    init(observer: TaskForProtocol?) {
        self.observer = observer
    }
    // MARK: Task List apI
    func taskForListApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.getUserProfile
                    UserApiModel().getUserProfileListApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(ApiResponseModel<[TaskForData]>.self, from: parsedData)
                                if userDict?.code == 200{
                                    self.taskList = userDict?.data ?? []
                                    self.observer?.updateTaskForSuccess()
                                }else if userDict?.code == 401 || userDict?.code == 403 {
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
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

//
//  NotificationsVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 11/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol NotificationProtocol {
    func updateNotifySuccess()
    func notifyIdsuccess()
    func deleteNotificationSuccess()
    func tokenNil()
}

class NotificationsVM{
    var observer:NotificationProtocol?
    var notifyData: [NotifyDatum]?

    init(observer: NotificationProtocol? = nil) {
        self.observer = observer
    }
    //MARK: Notification list api------------------
    func getNotifcationApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.notificationlistApi
                    UserApiModel().notificationAPiList( urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(NotifcationModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.notifyData = userDict?.data ?? []
                                    self.observer?.updateNotifySuccess()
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
    
    //MARK: notificationList By ID----------------
    func notificationListId(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.notificationlistApi)\(id)"
                    UserApiModel().notificationIDAPi(urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(NotifcationModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.notifyIdsuccess()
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
    
    //MARK: deleteNotification------------------
    func deleteNotifcationApi(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.notificationsDelete)\(id)"
                    UserApiModel().deleteNotificationAPI(url: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(NotifcationModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.deleteNotificationSuccess()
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

//MARK: Notifcation Model -----------
struct NotifcationModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [NotifyDatum]?
}


struct NotifyDatum: Codable {
    var id: Int?
    var title, description: String?
    var type, subType: Int?
    var senderID: String?
    var receiverID, readStatus: Int?
    var objectID: String?
    var objectDetail: ObjectDetail?
    var timestamp: String?

    enum CodingKeys: String, CodingKey {
        case id, title, description, type
        case subType = "sub_type"
        case senderID = "sender_id"
        case receiverID = "receiver_id"
        case readStatus = "read_status"
        case objectID = "object_id"
        case objectDetail = "object_detail"
        case timestamp
    }
}


struct ObjectDetail: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var announcesFrom: Int?
    var announcesFromName: String?
    var repeatType: Int?
    var startDate, startTime, startAt, startEpochTime: String?
    var taskFor: Int?
    var notes: String?
    var userID, status: Int?
    var timestamp: String?
    var user: User?

    enum CodingKeys: String, CodingKey {
        case id, title, description
        case announcesFrom = "announces_from"
        case announcesFromName = "announces_from_name"
        case repeatType = "repeat_type"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case taskFor = "task_for"
        case notes
        case userID = "user_id"
        case status, timestamp, user
    }
}

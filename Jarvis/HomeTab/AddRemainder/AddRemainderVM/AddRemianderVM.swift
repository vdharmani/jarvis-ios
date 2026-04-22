//
//  AddRemianderVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 28/03/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol AddRemainderProtocol {
    func addRemainderSuccess(id:Int?)
    func getReminderSuccess()
    func getReminderIdSuccess()
    func updateReminderIdSuccess()
    func deleteReminderIdSuccess(id:Int,calenderId:String?)
    func tokenNil()
}

class AddRemainderVM {
    var observer:AddRemainderProtocol?
    var getReminderData: [GetReminderData]?
    var data: AddReminderData?

    init(observer: AddRemainderProtocol) {
        self.observer = observer
    }
    var totalCount:Int?

    //MARK: Add Reminder API----------------------

    func addRemainderApi(dict:[String:Any],id:String?){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().addRemainderAPi(model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AddReminderModel.self, from: parsedData)
                                if userModel?.code == 200{
                                    self.observer?.addRemainderSuccess(id: userModel?.data?.id)
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 401 || userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }else{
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
    
    //MARK: Get Reminder API----------------------
    
    func getRemainderAPI(perPAge:Int,pageNo:Int) {
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    var signModel = SignupModel()
                    let finalUrl = "\(Constant.baseUrl + ApiName.getReminder)?per_page=\(perPAge)&page_no=\(pageNo)"
                    UserApiModel().getReminderApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(GetReminderModel.self, from: parsedData)//VoiceOnboardingData UpdateModel according to api
                            if userDict?.code == 200 {
                                self.totalCount = userDict?.total_count ?? Int()
                                if pageNo == 1 {
                                    self.getReminderData = userDict?.data ?? []

                                }else{
                                    self.getReminderData?.append(contentsOf: userDict?.data ?? [])
                                }
                                self.observer?.getReminderSuccess()
                            }else if userDict?.code == 401 || userDict?.code == 403 {
                                self.observer?.tokenNil()
                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    
    func getRemainderSearchAPI(search:String,perPAge:Int,pageNo:Int) {
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    let finalUrl = "\(Constant.baseUrl + ApiName.getReminder)?search_query=\(search)&per_page=\(perPAge)&page_no=\(pageNo)"
                    UserApiModel().getReminderApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(GetReminderModel.self, from: parsedData)//VoiceOnboardingData UpdateModel according to api
                            if userDict?.code == 200 {
                                self.totalCount = userDict?.total_count ?? Int()
                                if pageNo == 1 {
                                    self.getReminderData = userDict?.data ?? []

                                }else{
                                    self.getReminderData?.append(contentsOf: userDict?.data ?? [])
                                }
                                
                                self.observer?.getReminderSuccess()
                            }else if userDict?.code == 401 || userDict?.code == 403 {
                                self.observer?.tokenNil()
                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                    
                }
            }
        }
    }
    
    // MARK: Get Reminder Id API--------------------------
    
    func getReminderIdApi(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.setDefaultMaskType(.clear)
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.getReminderID
                    UserApiModel().getReminderIDApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(ApiResponseModel<[VoiceOnboardingData]>.self, from: parsedData)
                            if userDict?.code == 200{
                                self.observer?.getReminderIdSuccess()
                            }else if userDict?.code == 401 || userDict?.code == 403 {
                                self.observer?.tokenNil()
                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }}
        }
    }
    
    // MARK: Update ReminderID API---------------------------
    func updateReminderIdApi(dict:[String:Any],id:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.setDefaultMaskType(.clear)
                    SVProgressHUD.show()
                    UserApiModel().updateReminderId(id: id,model: dict as [String : AnyObject]) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)// Update Model
                                if userModel?.code == 200 {
                                    self.observer?.updateReminderIdSuccess()
                                }else if userModel?.code == 401 || userModel?.code == 403 {
                                    self.observer?.tokenNil()
                                }else{
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }
                            }
                        }
                    }
                }
                else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }}
        }
    }
    
    //MARK: Delete ReminderId API --------------------
    
    func deleteReminderIdApi(id:Int,calendarEventId:String?){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().deleteReminderIdAPi(id: id) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.deleteReminderIdSuccess(id: id, calenderId: calendarEventId)
                                }else if userModel?.code == 401 || userModel?.code == 403 {
                                    self.observer?.tokenNil()
                                }else{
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


//MARK: GetReminder Model
// MARK: - Welcome
struct GetReminderModel: Codable {
    var code, status,total_count,total_page,per_page: Int?
    var message: String?
    var data: [GetReminderData]?
}

// MARK: - Datum
struct GetReminderData: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var announcesFrom: Int?
    var announcesFromName: String?
    var repeatType: Int?
    var startDate, startTime, startAt, startEpochTime: String?
    var reminderFor, isFollowUp: Int?
    var notes,calendar_event_id: String?
    var userID, status: Int?
    var parentReminderID, timestamp: String?
    var user: User?
    var repeatDays:[Int]?
    var calendarId:String?
    enum CodingKeys: String, CodingKey {
        case id, title, description,calendar_event_id
        case announcesFrom = "announces_from"
        case announcesFromName = "announces_from_name"
        case repeatType = "repeat_type"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case reminderFor = "reminder_for"
        case isFollowUp = "is_follow_up"
        case notes
        case userID = "user_id"
        case status
        case parentReminderID = "parent_reminder_id"
        case timestamp,user
        case repeatDays = "repeat_days"
        case calendarId = "calendar_id"
    }
}

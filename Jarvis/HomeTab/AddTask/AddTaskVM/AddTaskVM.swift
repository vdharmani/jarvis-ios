//
//  AddTaskVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 25/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol AddTaskProtocol {
    func addTaskSuccess(dict:AddTaskData?)
    func tokenNil()
    func getAllTaskSuccess(filter:String)
    func getTaskIdSuccess()
    func updateTaskIdSuccess()
    func deleteTaskIdSuccess(calendarId:String,allSeriesDelete:Bool,date:Date,id:Int)
    func editTaskSuccess()
    func completeTask(calendarId:String,date:Date,id:Int)
}

class AddTaskVM{
    var observer: AddTaskProtocol?
    var getAllTaskList = [GETALLTASKData]()
    var total_count:Int?
    init(observer: AddTaskProtocol?) {
        self.observer = observer
    }
    // MARK: ADDTAsk API -----------------
    func addTask(dict:[String:Any]){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().addTaskApi(model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AddTaskModell.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.addTaskSuccess(dict: userModel?.data)
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                }else if userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }
                                else{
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
    
    func editTask(dict:[String:Any],id:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().editTaskApi(id: id,model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                
                                let userModel = try? JSONDecoder().decode(AddTaskModell.self, from: parsedData)
                                if userModel?.code == 200 {
                                    NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                                    self.observer?.editTaskSuccess()
                                }else if userModel?.code == 403{
                                    self.observer?.tokenNil()
                                }
                                else{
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
    
    // MARK: Get All Task ------------------
    func getAllTaskApi(filter:String,search_query:String,page_no:Int,per_page:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.getAllTask)?filter=\(filter)&search_query=\(search_query)&page_no=\(page_no)&per_page=\(per_page)"
                    UserApiModel().getAllTask(urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted)
                            let userDict = try? JSONDecoder().decode(GETALLTASKMODEL.self, from: parsedData ?? Data())
                            if userDict?.code == 200 {
                                self.total_count = userDict?.total_count ?? Int()
                                if page_no == 1 {
                                    self.getAllTaskList = userDict?.data ?? []
                                } else {
                                    self.getAllTaskList.append(contentsOf: userDict?.data ?? [])
                                }
                                self.observer?.getAllTaskSuccess(filter:filter)
                            }else if userDict?.code == 401 || userDict?.code == 403{
                                self.observer?.tokenNil()
                            }else{
                                
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
        
     
   
    
    // MARK: Get AllTaskId API -----------------
    
    func getTaskId(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.getTaskId
                    UserApiModel().getTaskIDApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(ApiResponseModel<[VoiceOnboardingData]>.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.getTaskIdSuccess()
                                }else if userDict?.code == 401 || userDict?.code == 403 {
                                    self.observer?.tokenNil()
                                }else{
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
    
    // MARK: Update Task Id API -----------------
    
    func updateTaskIdApi(title:String,description:String,announces_from:String,announces_from_name:String,start_date:String,start_time:String,start_epoch_time:String,repeat_type:String,notes:String,task_for:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.title = title
                    signModel.description = description
                    signModel.announces_from = announces_from
                    signModel.announces_from_name = announces_from_name
                    signModel.start_date = start_date
                    signModel.start_time = start_time
                    signModel.start_epoch_time = start_epoch_time
                    signModel.repeat_type = repeat_type
                    signModel.notes = notes
                    signModel.task_for = task_for
                    signModel.time_zone = TimeZone.current.identifier
                    SVProgressHUD.show()
                    UserApiModel().updateTaskID(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)// Update Model
                                if userModel?.code == 200 {
                                    self.observer?.updateTaskIdSuccess()
                                }else if userModel?.code == 401 || userModel?.code == 403 {
                                    self.observer?.tokenNil()
                                }else{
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
    //MARK: Delete TaskID API -----------
    
    func deleteTaskIdApi(id:Int,calendarId:String,allSeriesDelete:Bool,date:Date){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().deleteTaskIdAPi(id: id,type:allSeriesDelete == true ? "1" : "0") { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.deleteTaskIdSuccess(calendarId: calendarId, allSeriesDelete: allSeriesDelete, date: date, id: id)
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
    
    func completeTaskIdApi(id:Int,calendarId:String,date:Date){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().completeTaskIdAPi(id: id) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.completeTask(calendarId: calendarId, date: date, id: id)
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


//MARK: GETAPI MODEL
struct AddTaskModell: Codable {
    var code, status: Int?
    var message: String?
    var data: AddTaskData?
}

// MARK: - DataClass
struct AddTaskData: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var announcesFrom: Int?
    var announcesFromName: String?
    var repeatType: Int?
    var startDate: String?
    var startTime: String?
    var startAt: String?
    var startEpochTime: String?
    var taskFor: Int?
    var notes: String?
    var userId: Int?
    var status: Int?
    var timestamp: String?
    var calendarId:String?
    var user: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case announcesFrom = "announces_from"
        case announcesFromName = "announces_from_name"
        case repeatType = "repeat_type"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case taskFor = "task_for"
        case notes
        case userId = "user_id"
        case status
        case timestamp
        case user
        case calendarId = "calendar_id"
    }
}

// MARK: - User
struct User: Codable {
    var id: Int?
    var firstName: String?
    var lastName: String?
    var profileImage: String?
    var email: String?
    var role: Int?
    var timestamp: String?
    var phoneNo: String?
    var countryCode: String?
    var isNewUser: Int?
    var onboardingStep: Int?
    var signupType: Int?
    var voiceId: String?
    var voiceAudioURL: String?
    var notifyAnnoucements: Int?
    var notifyCommunication: Int?
    var notifyReminders: Int?
    var appleID: String?
    var googleID: String?
    var itunesConnected: Int?
    var itunesToken: String?
    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case profileImage = "profile_image"
        case email
        case role
        case timestamp
        case phoneNo = "phone_no"
        case countryCode = "country_code"
        case isNewUser = "is_new_user"
        case onboardingStep = "onboarding_step"
        case signupType = "signup_type"
        case voiceId = "voice_id"
        case voiceAudioURL = "voice_audio_url"
        case notifyAnnoucements = "notify_annoucements"
        case notifyCommunication = "notify_communication"
        case notifyReminders = "notify_reminders"
        case appleID = "apple_id"
        case googleID = "google_id"
        case itunesConnected = "itunes_connected"
              case itunesToken = "itunes_token"
    }
}

//MARK: GETALL TASK MODEL
struct GETALLTASKMODEL: Codable {
    var code, status: Int?
    var message: String?
    var data: [GETALLTASKData]?
    var total_count : Int?
    var per_page : Int?
    var total_page:Int?
}

// MARK: - Datum
struct GETALLTASKData: Codable {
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
    var repeatDays:[Int]?
    var calendarId:String?
    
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
        case repeatDays = "repeat_days"
        case calendarId = "calendar_id"
    }
}


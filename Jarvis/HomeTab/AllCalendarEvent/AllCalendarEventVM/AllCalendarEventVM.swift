//
//  AllCalendarEventVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 28/03/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol AllCalenderEventProtocol:AnyObject {
    func allEventSuccess()
    func tokenNil()
    func getAllEventsListSuccess()
    func getEventIdSuccess()
    func editEventSuccess()
    func deleteEventSuccess()
}


class AllCalendarEventVM{
    weak var observer:AllCalenderEventProtocol?
    var getAllCalendarData : [GetAllCalendarData]?
    var totalCount:Int?

    init(observer: AllCalenderEventProtocol?) {
        self.observer = observer
    }
    
    
    
    // MARK: allcalenderEventApi Call
    func allcalenderEventApi(dict:[String:Any]){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().allcalenderEvent(model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AllCalendarEventModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.allEventSuccess()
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
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    func editEvent(dict:[String:Any],id:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().editEvent(id:id,model: dict) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(AllCalendarEventModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.allEventSuccess()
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
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    // MARK: GetEvents aPi ----------
    func getEventsApi(user_latitude:String,user_longitude:String,per_page:Int,search_query:String,page_no:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.getEvents)?user_latitude=\(user_latitude)&user_longitude=\(user_longitude)&per_page=\(per_page)&search_query=\(search_query)&page_no=\(page_no)"
                    UserApiModel().getEventsListApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(GetAllCalendarModel.self, from: parsedData)
                            if userDict?.code == 200 {
                                self.totalCount = userDict?.total_count ?? Int()
                                if page_no == 1 {
                                    self.getAllCalendarData = userDict?.data ?? []
                                    } else {
                                        self.getAllCalendarData?.append(contentsOf: userDict?.data ?? [])
                                            }
//                                self.getAllCalendarData = userDict?.data ?? []
                                self.observer?.getAllEventsListSuccess()
                            }else if userDict?.code == 403 || userDict?.code == 401{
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
 
 
    //MARK: get EventID API ----------
    
    func geteventIdAPi(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.getEventsId
                    UserApiModel().getEventIDApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(ApiResponseModel<[VoiceOnboardingData]>.self, from: parsedData)//  VoiceOnboardingData UpdateModel according to api
                            if userDict?.code == 200 {
                                self.observer?.getEventIdSuccess()
                            }else if userDict?.code == 403 || userDict?.code == 401{
                                self.observer?.tokenNil()
                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection ?? "")
                }}
        }
    }
    
    //MARK: edit Event API
    
    func editEventIdApi(title:String,description:String,allDayEvent:String,start_date:String,start_time:String,startEpochTime:String,end_date:String,end_time:String,end_EpochTime:String,calender_type:String,location:String,latitude:String,city:String,state:String,district:String,zipcode:String,country:String,notes:String,user_Latitude:String,user_longitude:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.title = title
                    signModel.description = description
                    signModel.all_day_event = allDayEvent
                    signModel.start_date = start_date
                    signModel.start_time = start_time
                    signModel.start_epoch_time = startEpochTime
                    signModel.end_date = end_date
                    signModel.end_time = end_time
                    signModel.end_epoch_time = end_EpochTime
                    signModel.calender_type = calender_type
                    signModel.location = location
                    signModel.latitude = latitude
                    signModel.city = city
                    signModel.state = state
                    signModel.district = district
                    signModel.zipcode = zipcode
                    signModel.country = country
                    signModel.notes = notes
                    signModel.user_latitude = user_Latitude
                    signModel.user_longitude = user_longitude
                    signModel.time_zone = TimeZone.current.identifier
                    SVProgressHUD.show()
                    UserApiModel().editEventId(model: signModel) { respose, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = respose {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)// Update Model
                                if userModel?.code == 200 {
                                    self.observer?.editEventSuccess()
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
                }}
        }
    }
    
    //MARK: Delete EventID API -----------
    func deleteEventIDApi(id:Int){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    UserApiModel().deleteEventIdAPi(id:id) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    let filterList = self.getAllCalendarData?.filter({$0.id != id})
                                    self.getAllCalendarData = filterList
                                    self.observer?.deleteEventSuccess()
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
    
}

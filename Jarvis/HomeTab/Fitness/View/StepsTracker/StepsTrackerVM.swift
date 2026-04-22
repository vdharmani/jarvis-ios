//
//  StepsTrackerVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 04/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol StepsTrackerProtocol {
    func StepsTrackerSuccess()
    func fitnessHomeDataSuccess()
    func fitnessFilterGraphDaySuccess()
    func getFitnessDataByFitnessSuccess()
    func setCurrentValueForGoalByTypeSuccess()
    func tokenNil()
}


class StepsTrackerVM{
    var observer:StepsTrackerProtocol?
    var fitnessTrackerList: [FitnessTrackerData]?
    var GetFitnessDataType: GetFitnessDataTypeData?
    
    init(observer: StepsTrackerProtocol?) {
        self.observer = observer
    }
    //MARK: SET FITNESS GOAl API-----------------------------------
    func setFitnessGoaltypeApi(type:String,targetValue:String,epoch_Time:String,goal_date:String,type_Id:String,bmin:String,bmax:String,currentValue:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.type = type
                    signModel.target_value = targetValue
                    signModel.epoch_time = epoch_Time
                    signModel.goal_date = goal_date
                    signModel.type_id = type_Id
                    signModel.value = currentValue
                    let metadataDict: [String: Any] = [
                        "bpm_min": bmin,
                        "bpm_max": bmax
                    ]
                    if let jsonData = try? JSONSerialization.data(withJSONObject: metadataDict, options: []),
                       let jsonString = String(data: jsonData, encoding: .utf8) {
                        signModel.metadata = jsonString
                        SVProgressHUD.show()
                        UserApiModel().setFitnessGoalType(model: signModel) { response, error in
                            SVProgressHUD.dismiss()
                            
                            if let jsonResponse = response {
                                if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse as Any,options: []){
                                    let userModel = try? JSONDecoder().decode(SetFitnessGoalModel.self, from: parsedData)
                                    if userModel?.code == 200 {
                                        self.observer?.StepsTrackerSuccess()
                                    }else if userModel?.code == 401 || userModel?.code == 403 {
                                        self.observer?.tokenNil()
                                    }else {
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
    //MARK: setCurrentValueForGoalByType API---------------------------
    func setCurrentValueForGoalByTypeApi(type:String,value:String,epoch_Time:String,date:String,type_Id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.type = type
                    signModel.value = value
                    signModel.date = date
                    signModel.epoch_time = epoch_Time
                    signModel.type_id = type_Id
                    let metadataDict: [String: Any] = [
                        "bpm_min": "0",
                        "bpm_max": "0"
                    ]
                    if let jsonData = try? JSONSerialization.data(withJSONObject: metadataDict, options: []),
                       let jsonString = String(data: jsonData, encoding: .utf8) {
                        signModel.metadata = jsonString
                    }
                    SVProgressHUD.show()
                    UserApiModel().setCurrentValueForGoalByTypeApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse,options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(SetFitnessGoalModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.setCurrentValueForGoalByTypeSuccess()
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
    
    
    //MARK: GET USER FITNESS HOME API--------------------------------
    
    func getUSerFitnessHomeApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = (Constant.baseUrl + ApiName.getUserFitnessHome)
                    UserApiModel().getUserFitnessHome(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(FitnessTrackerModel.self, from: parsedData)
                            if userDict?.code == 200 {
                                self.fitnessTrackerList = userDict?.data ?? []
                                self.observer?.fitnessHomeDataSuccess()
                            }else if userDict?.code == 401 || userDict?.code == 403{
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
    
    //MARK: GET FitnessGRAPH DATA FILTER BY FITNESS TYPE---------------------
    
    func getFitnessGraphDataFilterFitnessType(typeId:String,type:String,days:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.type_id = typeId
                    signModel.type = type
                    signModel.days = days
                    SVProgressHUD.show()
                    UserApiModel().getFitnessGraphDataByDayFilterByFitnessTypeAPI(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                            if userModel?.code == 200 {
                                self.observer?.fitnessFilterGraphDaySuccess()
                            }else if userModel?.code == 401 || userModel?.code == 403 {
                                self.observer?.tokenNil()
                            }else{
                                NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    //MARK: getFitnessDataByFitnessType API CALL--------------
    
    func getFitnessDataByFitnessType(typeId: String, type: String, epochTime: String) {
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking {
                    var signModel = SignupModel()
                    signModel.type_id = typeId
                    signModel.type = type
                    signModel.epoch_time = epochTime
                    
                    SVProgressHUD.show()
                    
                    UserApiModel().getFitnessDataByFitnessTypeApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        
                        // Check if response exists
                        guard let response = response else {
                            NotificationAlert.notificationAlert(titles: "Empty response from server")
                            return
                        }
                        
                        // Make sure response is JSON compatible
                        if JSONSerialization.isValidJSONObject(response) {
                            do {
                                let jsonData = try JSONSerialization.data(withJSONObject: response, options: [])
                                let userModel = try JSONDecoder().decode(GetFitnessDataTypeModel.self, from: jsonData)
                                
                                switch userModel.code {
                                case 200:
                                    self.GetFitnessDataType = userModel.data ?? GetFitnessDataTypeData()
                                    self.observer?.getFitnessDataByFitnessSuccess()
                                case 401, 403:
                                    self.observer?.tokenNil()
                                default:
                                    NotificationAlert.notificationAlert(titles: userModel.message ?? "Something went wrong")
                                }
                                
                            } catch {
                                print("JSON parsing error:", error)
                                NotificationAlert.notificationAlert(titles: "Failed to parse response")
                            }
                        } else {
                            NotificationAlert.notificationAlert(titles: "Invalid JSON response from server")
                            print("Invalid JSON:", response)
                        }
                    }
                    
                } else {
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }    
}


struct SetFitnessGoalModel: Codable {
    var code, status: Int?
    var message, data: String?
}



struct GetFitnessDataTypeModel: Codable {
    var code, status: Int?
    var message: String?
    var data: GetFitnessDataTypeData?
}

// MARK: - DataClass
struct GetFitnessDataTypeData: Codable {
    var fitnessData: FitnessTrackerData?
    var graphData: [GraphDatum]?
    var weeklyEntriesData: [WeeklyEntriesData]?
    
    enum CodingKeys: String, CodingKey {
        case fitnessData = "fitness_data"
        case graphData = "graph_data"
        case weeklyEntriesData = "weekly_entries_data"
    }
}

// MARK: - FitnessData
struct FitnessData: Codable {
    var id: Int?
    var title, description: String?
    var filePath: String?
    var type, measureUnit: Int?
    var unitName: String?
    var goal: Goal?
    var currentValue: CurrentValue?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description
        case filePath = "file_path"
        case type
        case measureUnit = "measure_unit"
        case unitName = "unit_name"
        case goal
        case currentValue = "current_value"
    }
}

// MARK: - GraphDatum
struct GraphDatum: Codable {
    var x, y: String?
}

struct WeeklyEntriesData: Codable {
    var weekDay, unitName, value: String?
    
    enum CodingKeys: String, CodingKey {
        case weekDay = "week_day"
        case unitName = "unit_name"
        case value
    }
}



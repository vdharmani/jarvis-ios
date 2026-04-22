//
//  UserApiModel.swift
//  Take Off
//
//  Created by dr mac on 11/12/24.
//

import Foundation
import Alamofire
import SVProgressHUD

class UserApiModel {
    static let instance  = UserApiModel()
    func userLogin(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPOSTSURL( Constant.baseUrl + ApiName.loginApi, params: (model.convertDict() as? [String:Any]), headers: nil, success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func updateLastTimeStatus(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.updateStatus, params: (model.convertDict() as? [String:Any]), headers: ["Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func changePassword(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.changePassword, params: (model.convertDict() as? [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    
    func addTaskApi(model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addTask, params: model, headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func editTaskApi(id:Int ,model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.updateTask)/\(id)"
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData(url, params: model, headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func addOtherLocationType(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addOtherLocation, params: (model.convertDict() as? [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func ItunesConnectApi(isConnected: Int, model:HomeModel,completion: @escaping (NSDictionary?,String?) -> Void){
        let params: [String: Any] = [
            "itunes_connected": isConnected
        ]
        let headers: HTTPHeaders = [
            "Authorization": "Bearer \(DataManager.token ?? "")",
            "Accept": "application/json"
        ]
        AFWrapperClass.sharedInstance.requestPOSTSURL(
            Constant.baseUrl + ApiName.ItunesMusic,
            params: params,
            headers: headers,
            success: { response in
                print(response)
                // Save toggle locally
                UserDefaults.standard.set(1, forKey: "itunes_connected")
                completion(response,nil)
            }, failure: { (error) in
                print(error.debugDescription)
                completion(nil,error.debugDescription)
            })
    }
    
    func logoutApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPOSTSURL( Constant.baseUrl + ApiName.logoutApi, params: (model.convertDict() as? [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func deleteAccountApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestGETURL( Constant.baseUrl + ApiName.deleteApi, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func createRoomApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.createRoomApi, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func userForgotPassword(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.forgotApi, params: (model.convertDict() as? [String:Any]), headers: nil, success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func addNameApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addNameApi, params: (model.convertDict() as? [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func onBoardingDataApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.onBoardingStep, params: (model.convertDict() as? [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func allcalenderEvent(model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addEvent, params: (model), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func editEvent(id:Int, model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.editEvent)/\(id)"
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData(url, params: model, headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    
    func saveMusicApi(model:SpotifyTrackData,trackImage:UIImage,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.upload(strURL: Constant.baseUrl + ApiName.saveMusic1, params: ["artist_name":model.artist_name ?? "","image":trackImage.jpegData(compressionQuality: 1) ?? Data(),"track_name":model.track_name ?? "","track_url":model.track_url ?? "","track_id":model.track_url ?? ""], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )"],showloader: false) { _, _ in
            
        }
        
    }
    
    func saveMusicApii(model:MusicModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPOSTSURL( Constant.baseUrl + ApiName.saveMusic, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    
    func setFitnessGoalType(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.setFitnessGoalType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    public enum NetworkResponseStatus {
        case success
        case failure
        case error(string: String?)
    }
    
    func getAppleITunesApi(token:String,path: String, parameters: [String:Any]?,isLoder:Bool = true, isHeader:Bool = false,completionHandler: @escaping (_ response: Any?,_ status: NetworkResponseStatus) -> Void) {
        let requestPath = "https://itunes.apple.com/search?term=\(path)&entity=song&limit=50&country=US"
        if isLoder {
            SVProgressHUD.setDefaultMaskType(.clear)
            SVProgressHUD.show()
        }
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        AF.request(requestPath,method: .get,parameters: parameters,encoding: URLEncoding.default,headers: headers).responseJSON { response in
            
            switch response.result {
            case .success(let value):
                print(value,"Value12")
                if let json = value as? [String: Any] {
                    completionHandler(json, .success)
                }
            case .failure(let error):
                if error.underlyingError?.localizedDescription == "A server with the specified hostname could not be found."{
                    NotificationAlert.notificationAlert(titles: "Unable to connect to the server. Please check your internet connection or try again later")
                }
                else{
                    NotificationAlert.notificationAlert(titles: error.localizedDescription)
                }
            }
            DispatchQueue.main.async {
                if isLoder {
                    SVProgressHUD.dismiss()
                }
            }
        }
    }
    
    func getAppleITunesBrowseNewApi(token: String, path: String, parameters: [String: Any]? = nil, isLoder: Bool = true, isHeader: Bool = false, completionHandler: @escaping (_ response: Any?, _ status: NetworkResponseStatus) -> Void) {
        
        let requestPath = "https://itunes.apple.com/search?term=\(path)&entity=song&limit=200&country=US"
        
        if isLoder {
            SVProgressHUD.setDefaultMaskType(.clear)
            SVProgressHUD.show()
        }
        
        let headers: HTTPHeaders = [
            "Accept": "application/json"
        ]
        
        AF.request(requestPath, method: .get, parameters: parameters, encoding: URLEncoding.default, headers: headers).responseJSON { response in
            
            switch response.result {
            case .success(let value):
                print(value, "Value12")
                if let json = value as? [String: Any],
                   let results = json["results"] as? [[String: Any]] {
                    
                    // Filter songs released within last 30 days
                    let filteredResults = self.filterLastWeekSongs(from: results)
                    
                    completionHandler(["results": filteredResults], .success)
                } else {
                    completionHandler(nil, .failure)
                }
                
            case .failure(let error):
                if error.underlyingError?.localizedDescription == "A server with the specified hostname could not be found." {
                    NotificationAlert.notificationAlert(titles: "Unable to connect to the server. Please check your internet connection or try again later")
                } else {
                    NotificationAlert.notificationAlert(titles: error.localizedDescription)
                }
                completionHandler(nil, .failure)
            }
            
            DispatchQueue.main.async {
                if isLoder {
                    SVProgressHUD.dismiss()
                }
            }
        }
    }
    
    func filterLastWeekSongs(from results: [[String: Any]]) -> [[String: Any]] {
        let formatter = ISO8601DateFormatter()
        let now = Date()
        
        guard let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) else {
            return []
        }
        
        return results.filter {
            if let dateString = $0["releaseDate"] as? String,
               let releaseDate = formatter.date(from: dateString) {
                return releaseDate >= oneWeekAgo && releaseDate <= now
            }
            return false
        }
    }
    
    func setCurrentValueForGoalByTypeApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.setCurrentValueForGoalByType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func getFitnessGraphDataByDayFilterByFitnessTypeAPI(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.getFitnessGraphDataByDayFilterByFitnessType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func getFitnessDataByFitnessTypeApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.getFitnessDataByFitnessType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func addOtherLoactionApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addOtherLocation, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func addRemainderAPi(model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addReminder, params: model, headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func deleteEventIdAPi(id:Int,completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.deleteEvent)/\(id)"
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData(url, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func selectLanguageAPI(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.selectLanguageToTalkWithJarvis, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func deleteTaskIdAPi(id:Int ,type:String,completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.deleteTask)/\(id)"
        AFWrapperClass.sharedInstance.requestPOSTSURL(url, params: ["is_delete_all":type], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func deleteReminderIdAPi(id:Int,completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.deleteReminder)/\(id)"
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData(url, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func completeTaskIdAPi(id:Int,completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.markTaskAsComplete)/\(id)"
        AFWrapperClass.sharedInstance.requestPOSTSURL(url, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func editEventId(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.editEvent, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func addUserLocationToSpecificTypeApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.addUserLocationToSpecificType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func deleteSpecificAddressApi(model:SignupModel,finalurl:String,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( finalurl, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func makeLocationAddressDefaultApi(model:SignupModel,finalurl:String,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( finalurl, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func updateTaskID(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.updateTaskId, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func updateReminderId(id:Int, model:[String:AnyObject],completion: @escaping (NSDictionary?,String?) -> Void){
        let url = "\(Constant.baseUrl + ApiName.updateReminderID)/\(id)"
        
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData(url, params: model, headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response ,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func profileApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestGETURL( Constant.baseUrl + ApiName.getProfileApi, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func privacySettingApi(params: [String: Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPOSTSURL( Constant.baseUrl + ApiName.updateUserPreference, params: params as [String : AnyObject], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func updateUserNotificationApi(params: [String: Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPOSTSURL( Constant.baseUrl + ApiName.updateUserNotificationPreference, params: params as [String : AnyObject], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    
    func getUserNotificationPreferenceList(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestGETURL( Constant.baseUrl + ApiName.getUserNotificationPreference, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func getLocationType(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestGETURL( Constant.baseUrl + ApiName.getUserLocationType, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"], success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    
    
    func appleLogin(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.appleLogin, params: (model.convertDict() as? [String:Any]), headers: ["Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func googleLogin(model:[String:Any],completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.googleLogin, params: model, headers: ["Accept" : "application/json"], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func userVerifyEmail(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.emailVerify, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func rejectLoadApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.rejectLoadOffer, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func chatListApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.chatListApi, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func sendMessageApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.sendMessageApi, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func getAllMessageApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.getAllMessageApi, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func unreadMsgApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.unreadMsg, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    func deleteChatList(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.requestPostWithMultiFormData( Constant.baseUrl + ApiName.deleteChatListApi, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
            print(response)
            completion(response,nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil,error.debugDescription)
        })
    }
    
    func markCompleteApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        //        AFWrapperClass.sharedInstance.upload( Constant.baseUrl + ApiName.markasComplete, params: (model.convertDict() as? [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""], success: { (response) in
        //            print(response)
        //            completion(response,nil)
        //        }, failure: { (error) in
        //            print(error.debugDescription)
        //            completion(nil,error.debugDescription)
        //        })
        
        AFWrapperClass.sharedInstance.upload(strURL: Constant.baseUrl + ApiName.markasComplete, params: (model.convertDict() as! [String:Any]), headers: ["Auth-Token":DataManager.token ?? ""]) { (response, error) in
            print("parameters ===== >>> ", model)
            if let dict = response{
                print("dict ===== >>> ", dict)
                completion(response as NSDictionary?,nil)
            }
            else{
                completion(nil,error)
            }
        }
    }
    func acceptLoadApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        AFWrapperClass.sharedInstance.upload(strURL: Constant.baseUrl + ApiName.acceptLoadOffer, params: (model.convertDict() as! [String:Any]), headers: ["Auth-Token": DataManager.token ?? ""]) { (response, error) in
            print("parameters ===== >>> ", model)
            if let dict = response{
                print("dict ===== >>> ", dict)
                completion(response as NSDictionary?,nil)
            }
            else{
                completion(nil,error)
            }
        }
    }
    
    
    func getVerifyEmailStatus(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func voiceOnboardingAPi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getEventsListApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func getUserFitnessHome(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getTaskIDApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getUserProfileListApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getAllTask(urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    
    func homeApiData(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getRecentPlayedTrackApiData(completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(Constant.baseUrl + ApiName.getMusic, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func notificationAPiList(urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getMusicUpdateApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getLanguageToTalktoJArvisApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func notificationIDAPi(urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: [:], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    
    func deleteNotificationAPI(url: String, completion: @escaping (NSDictionary?, String?) -> Void) {
        let headers: HTTPHeaders = [
            "Authorization": "Bearer \(DataManager.token ?? "")",
            "Accept": "application/json"
        ]

        AFWrapperClass.sharedInstance.requestDeleteURL(url, params: [:], headers: headers, success: { response in
            print("Response: \(response)")
            if let dict = response as? NSDictionary {
                completion(dict, nil)
            } else {
                completion(nil, "Invalid response format")
            }
        }, failure: { error in
            print("Error: \(error.debugDescription)")
            completion(nil, error.debugDescription)
        })
    }
    
    
    func getReminderApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func getEventIDApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func getReminderIDApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func payrollDetailStatusApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func loadOfferDetailApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func notificationApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func notificationReadStatusApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func payrollsApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    func loadOfferDetailTransitApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func homeApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func loadOfferListApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func loadTransitApi(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token":DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func getProfile(model: SignupModel,urls:String, completion: @escaping (NSDictionary?, String?) -> Void) {
        AFWrapperClass.sharedInstance.requestGETURL(urls, params: (model.convertDict() as? [String:AnyObject]), headers: ["Content-Type":"application/json","Auth-Token": DataManager.token ?? ""],  success: { (response) in
            print(response)
            completion((response as! NSDictionary),nil)
        }, failure: { (error) in
            print(error.debugDescription)
            completion(nil, error.debugDescription)
        })
    }
    
    func signUpApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        
        AFWrapperClass.sharedInstance.upload(strURL:Constant.baseUrl + ApiName.signupApi, params: (model.convertDict() as! [String:Any]), headers: nil) { (response, error) in
            print("parameters ===== >>> ", model)
            if let dict = response{
                print("dict ===== >>> ", dict)
                completion(response as NSDictionary?,nil)
            }
            else{
                completion(nil,error)
            }
        }
    }
    
    func editProfileApi(model:SignupModel,completion: @escaping (NSDictionary?,String?) -> Void){
        
        AFWrapperClass.sharedInstance.upload(strURL:Constant.baseUrl + ApiName.editProfile, params: (model.convertDict() as! [String:Any]), headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"]) { (response, error) in
            print("parameters ===== >>> ", model)
            if let dict = response{
                print("dict ===== >>> ", dict)
                completion(response as NSDictionary?,nil)
            }
            else{
                completion(nil,error)
            }
        }
    }
    
    func updateTaskID(model: [String:Any],urls:String) {
        AFWrapperClass.sharedInstance.requestPOSTSURL(urls, params: model as [String : AnyObject], headers: ["Authorization": "Bearer \(DataManager.token ?? "" )","Accept" : "application/json"],  success: { (response) in
        
        }, failure: { (error) in
      
        })
    }
}


import Foundation
struct SignupModel :Decodable{
    var music: [MusicModel]?
    var dob:String?
    var first_name:String?
    var last_name:String?
    var email:String?
    var password:String?
    var phone:String?
    var phone_no:String?
    var truck_number:String?
    var id_number:String?
    var profile_image:Data?
    var device_type:String?
    var device_token:String?
    var old_password:String?
    var new_password:String?
    var receiver_id:String?
    var booking_id:String?
    var payroll_id:String?
    var user_role:String?
    var search:String?
    var per_page:String?
    var page_no:String?
    var room_id:String?
    var message:String?
    var driver_signature:Data?
    var country_code:String?
    var login_status:String?
    var driver_delivery_proof:Data?
    var password_confirmation:String?
    var apple_id:String?
    var login_type:String?
    var step:String?
    var is_detail_get:String?
    var allow_notification:String?
    var remind_me_later:String?
    var voice_setup_skip:String?
    
    var title:String?
    var announces_from:String?
    var announces_from_name:String?
    var start_date:String?
    var start_time:String?
    var start_epoch_time:String?
    var repeat_type:String?
    var notes:String?
    var task_for:String?
    var description:String?
    var all_day_event:String?
    var end_date:String?
    var end_time:String?
    var end_epoch_time:String?
    var calender_type:String?
    var location:String?
    var latitude:String?
    var longitude:String?
    var city:String?
    var state:String?
    var district:String?
    var zipcode:String?
    var country:String?
    var user_latitude:String?
    var user_longitude:String?
    var search_query:String?
    var reminder_for:String?
    var is_follow_up:String?
    var calendar_event_id:String?
    var name:String?
    var full_address:String?
    var user_loc_type_id:String?
    var is_default:String?
    var filter:String?
    var type:String?
    var target_value:String?
    var epoch_time:String?
    var goal_date:String?
    var type_id:String?
    var days:String?
    var metadata:String?
    var value:String?
    var date:String?
    
    var artist_id:String?
    var artist_name:String?
    var artist_view_url:String?
    var artwork_url_100:String?
    var artwork_url_30:String?
    var artwork_url_60:String?
    var collection_artist_id:String?
    var collection_artist_name:String?
    var collection_censored_name:String?
    var collection_explicitness:String?
    var collection_id:String?
    var collection_name:String?
    var collection_price:String?
    var collection_view_url:String?
    var currency:String?
    var disc_count:String?
    var disc_number:String?
    var is_streamable:Bool?
    var kind:String?
    var preview_url:String?
    var primary_genre_name:String?
    var release_date:String?
    var track_censored_name:String?
    var track_count:String?
    var track_explicitness:String?
    var track_id:String?
    var track_name:String?
    var track_number:String?
    var track_price:String?
    var track_time_millis:String?
    var track_view_url:String?
    var wrapper_type:String?
    var language_id:String?
    var time_zone:String?
    var notify_location:Int?
    var notify_microphone:Int?
    var notify_notification:Int?
    
    
    private enum CodingKeys : String, CodingKey {
        case first_name,last_name,email,password,dob,phone,truck_number,id_number,profile_image,device_type,device_token,new_password,old_password,receiver_id,booking_id,payroll_id,user_role,search,per_page,page_no,room_id,message,driver_signature,country_code,login_status,driver_delivery_proof,password_confirmation,phone_no,apple_id,login_type,step,is_detail_get,allow_notification,remind_me_later,voice_setup_skip,title,announces_from,announces_from_name,start_date,start_time,start_epoch_time,repeat_type,notes,task_for,description,all_day_event,end_date,end_time,end_epoch_time,calender_type,location,latitude,longitude,city,state,district,zipcode,country,user_latitude,user_longitude,search_query,reminder_for,is_follow_up,name,full_address,user_loc_type_id,is_default,filter,type,target_value,epoch_time,goal_date,type_id,days,metadata,value,date,
             artist_id,artist_name,artist_view_url,artwork_url_100,artwork_url_30,artwork_url_60,collection_artist_id,collection_artist_name,collection_censored_name,collection_explicitness,collection_id,collection_name,collection_price,collection_view_url,currency,disc_count,disc_number,is_streamable,kind,preview_url,primary_genre_name,release_date,track_censored_name,track_count,track_explicitness,track_id,track_name,track_number,track_price,wrapper_type,track_view_url,track_time_millis,language_id,time_zone,notify_location,notify_microphone,notify_notification,calendar_event_id
    }
    
    func convertDict()-> NSMutableDictionary {
        let dict = NSMutableDictionary()
        dict.setValue(self.calendar_event_id, forKey: "calendar_event_id")
        dict.setValue(self.language_id, forKey: "language_id")
        dict.setValue(self.notify_location, forKey: "notify_location")
        dict.setValue(self.notify_microphone, forKey: "notify_microphone")
        dict.setValue(self.notify_notification, forKey: "notify_notification")
        dict.setValue(self.artist_id, forKey: "artist_id")
        dict.setValue(self.artist_name, forKey: "artist_name")
        dict.setValue(self.artist_view_url, forKey: "artist_view_url")
        dict.setValue(self.artwork_url_100, forKey: "artwork_url_100")
        dict.setValue(self.artwork_url_30, forKey: "artwork_url_30")
        dict.setValue(self.artwork_url_60, forKey: "artwork_url_60")
        dict.setValue(self.collection_artist_id, forKey: "collection_artist_id")
        dict.setValue(self.collection_artist_name, forKey: "collection_artist_name")
        dict.setValue(self.collection_censored_name, forKey: "collection_censored_name")
        dict.setValue(self.collection_explicitness, forKey: "collection_explicitness")
        dict.setValue(self.collection_id, forKey: "collection_id")
        dict.setValue(self.collection_name, forKey: "collection_name")
        dict.setValue(self.collection_price, forKey: "collection_price")
        dict.setValue(self.collection_view_url, forKey: "collection_view_url")
        dict.setValue(self.currency, forKey: "currency")
        dict.setValue(self.disc_count, forKey: "disc_count")
        dict.setValue(self.disc_number, forKey: "disc_number")
        dict.setValue(self.is_streamable, forKey: "is_streamable")
        dict.setValue(self.kind, forKey: "kind")
        dict.setValue(self.preview_url, forKey: "preview_url")
        dict.setValue(self.primary_genre_name, forKey: "primary_genre_name")
        dict.setValue(self.release_date, forKey: "release_date")
        dict.setValue(self.track_censored_name, forKey: "track_censored_name")
        dict.setValue(self.track_count, forKey: "track_count")
        dict.setValue(self.track_explicitness, forKey: "track_explicitness")
        dict.setValue(self.track_id, forKey: "track_id")
        dict.setValue(self.track_name, forKey: "track_name")
        dict.setValue(self.track_number, forKey: "track_number")
        dict.setValue(self.track_price, forKey: "track_price")
        dict.setValue(self.track_time_millis, forKey: "track_time_millis")
        dict.setValue(self.track_view_url, forKey: "track_view_url")
        dict.setValue(self.wrapper_type, forKey: "wrapper_type")
        dict.setValue(self.time_zone, forKey: "time_zone")
        
        
        
        dict.setValue(self.metadata, forKey: "metadata")
        dict.setValue(self.reminder_for, forKey: "reminder_for")
        dict.setValue(self.value, forKey: "value")
        dict.setValue(self.date, forKey: "date")
        dict.setValue(self.name, forKey: "name")
        dict.setValue(self.full_address, forKey: "full_address")
        dict.setValue(self.is_follow_up, forKey: "is_follow_up")
        dict.setValue(self.user_loc_type_id, forKey: "user_loc_type_id")
        dict.setValue(self.is_default, forKey: "is_default")
        dict.setValue(self.filter, forKey: "filter")
        dict.setValue(self.type, forKey: "type")
        dict.setValue(self.target_value, forKey: "target_value")
        dict.setValue(self.epoch_time, forKey: "epoch_time")
        dict.setValue(self.goal_date, forKey: "goal_date")
        dict.setValue(self.type_id, forKey:"type_id")
        dict.setValue(self.days, forKey: "days")
        dict.setValue(self.search_query, forKey: "search_query")
        dict.setValue(self.user_longitude, forKey: "user_longitude")
        dict.setValue(self.user_latitude, forKey: "user_latitude")
        dict.setValue(self.country, forKey: "country")
        dict.setValue(self.zipcode, forKey: "zipcode")
        dict.setValue(self.district, forKey: "district")
        dict.setValue(self.state, forKey: "state")
        dict.setValue(self.city, forKey: "city")
        dict.setValue(self.location, forKey: "location")
        dict.setValue(self.latitude, forKey: "latitude")
        dict.setValue(self.longitude, forKey: "longitude")
        dict.setValue(self.end_epoch_time, forKey: "end_epoch_time")
        dict.setValue(self.calender_type, forKey: "calender_type")
        dict.setValue(self.end_time, forKey: "end_time")
        dict.setValue(self.all_day_event, forKey: "all_day_event")
        dict.setValue(self.end_date, forKey: "end_date")
        dict.setValue(self.description, forKey: "description")
        dict.setValue(self.title, forKey: "title")
        dict.setValue(self.announces_from, forKey: "announces_from")
        dict.setValue(self.announces_from_name, forKey: "announces_from_name")
        dict.setValue(self.start_date, forKey: "start_date")
        dict.setValue(self.start_time, forKeyPath: "start_time")
        dict.setValue(self.start_epoch_time, forKey: "start_epoch_time")
        dict.setValue(self.repeat_type, forKey: "repeat_type")
        dict.setValue(self.notes, forKey: "notes")
        dict.setValue(self.task_for, forKey: "task_for")
        dict.setValue(self.voice_setup_skip, forKey: "voice_setup_skip")
        dict.setValue(self.is_detail_get, forKey: "is_detail_get")
        dict.setValue(self.step, forKey: "step")
        dict.setValue(self.allow_notification, forKey: "allow_notification")
        dict.setValue(self.remind_me_later, forKey: "remind_me_later")
        dict.setValue(self.password_confirmation, forKey: "password_confirmation")
        dict.setValue(self.message, forKey: "message")
        dict.setValue(self.login_status, forKey: "login_status")
        dict.setValue(self.driver_delivery_proof, forKey: "driver_delivery_proof")
        dict.setValue(self.driver_signature, forKey: "driver_signature")
        dict.setValue(self.country_code, forKey: "country_code")
        dict.setValue(self.room_id, forKey: "room_id")
        dict.setValue(self.page_no, forKey: "page_no")
        dict.setValue(self.per_page, forKey: "per_page")
        dict.setValue(self.payroll_id, forKey: "payroll_id")
        dict.setValue(self.user_role, forKey: "user_role")
        dict.setValue(self.search, forKey: "search")
        dict.setValue(self.receiver_id, forKey: "receiver_id")
        dict.setValue(self.first_name, forKey: "first_name")
        dict.setValue(self.last_name, forKey: "last_name")
        dict.setValue(self.email, forKey: "email")
        dict.setValue(self.password, forKey: "password")
        dict.setValue(self.dob, forKey: "dob")
        dict.setValue(self.phone, forKey: "phone")
        dict.setValue(self.truck_number, forKey: "truck_number")
        dict.setValue(self.id_number, forKey: "id_number")
        dict.setValue(self.profile_image, forKey: "profile_image")
        dict.setValue(self.device_type, forKey: "device_type")
        dict.setValue(self.device_token, forKey: "device_token")
        dict.setValue(self.new_password, forKey: "new_password")
        dict.setValue(self.old_password, forKey: "old_password")
        dict.setValue(self.booking_id, forKey: "booking_id")
        dict.setValue(self.phone_no, forKey: "phone_no")
        dict.setValue(self.apple_id, forKey: "apple_id")
        dict.setValue(self.login_type, forKey: "login_type")
        return dict
    }
}

import Foundation
import Network

class NetworkMonitor {
    static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    var isConnected: Bool = false
    
    private init() {
        self.monitor.pathUpdateHandler = { path in
            self.isConnected = path.status == .satisfied
            DispatchQueue.main.async {
                if self.isConnected {
                    print("Connected to the network")
                    self.checkInternetConnectivity { isWorking in
                        if isWorking {
                            print("Internet is working")
                        } else {
                            print("Internet is not working")
                        }
                    }
                } else {
                    print("No network connection")
                }
            }
        }
        self.monitor.start(queue: self.queue)
    }
    
    func checkInternetConnectivity(completion: @escaping (Bool) -> Void) {
        completion(true)
    }
}

extension String{
    public enum NetworkResponseStatus {
        case success
        case error(string: String?)
    }
}


struct SpotifyTrackData :Decodable{
    var artist_name:String?
    var track_url:String?
    var track_name:String?
    var track_image:String?
    var imageData:Data?
}

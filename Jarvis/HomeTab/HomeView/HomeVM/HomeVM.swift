//
//  HomeVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 02/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol HomeProtocol {
    func updateSucess()
    func tokenNil()
    func completeTask(calendarId:String,date:Date,id:Int)
}

class HomeVM {
    var observer:HomeProtocol?
    var homeList = [HomeData]()
    var musicList: [MusicModel] = []
    init(observer: HomeProtocol?) {
        self.observer = observer
    }
    
    //MARK: HomeApi Call
    func homeApiCall(filter:String,search_query:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.homeApiData)?filter=\(filter)&search_query=\(search_query)"
                    UserApiModel().homeApiData(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            do {
                                let parsedData = try JSONSerialization.data(withJSONObject: jsonResponse, options: [])
//                                let userDict = try JSONDecoder().decode(HomeModel.self, from: parsedData)
                                // success
                                let root = try JSONSerialization.jsonObject(with: parsedData, options: []) as? [String: Any]
                                if let data = root?["data"] as? [String: Any],
                                   let userJSON = data["user"] {

                                    let userData = try JSONSerialization.data(withJSONObject: userJSON)
                                    let user = try JSONDecoder().decode(UserData.self, from: userData)
                                    print("Successfully decoded user:", user)

                                    // Now decode HomeData separately (without user)
                                    var cleanedData = data
                                    cleanedData.removeValue(forKey: "user") // remove to avoid re-decoding

                                    let homeDataRaw = try JSONSerialization.data(withJSONObject: cleanedData)
                                    var homeData = try JSONDecoder().decode(HomeData.self, from: homeDataRaw)

                                    // Inject user manually
                                    homeData.user = user

                                    // Use it
                                    self.homeList = [homeData]
                                    self.observer?.updateSucess()
                                }

                         
                            } catch {
                                print("Decoding failed: \(error)")
                                NotificationAlert.notificationAlert(titles: error.localizedDescription ?? "")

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

//
//  DataManager.swift
//  SportCasnio
//
//  Created by dr mac on 23/2/24.
//

import Foundation

class DataManager {
    static let shared = DataManager()
    private let musicListKey = "savedMusicList"
    
    func saveMusicList(_ list: [MusicModel]) {
            do {
                let data = try JSONEncoder().encode(list)
                UserDefaults.standard.set(data, forKey: musicListKey)
            } catch {
                print("Failed to encode music list:", error)
            }
        }
      
    func getMusicList() -> [MusicModel] {
            guard let data = UserDefaults.standard.data(forKey: musicListKey) else { return [] }
            do {
                return try JSONDecoder().decode([MusicModel].self, from: data)
            } catch {
                print("Failed to decode music list:", error)
                return []
            }
        }
    
    static var deviceToken:String? {
        set {
            UserDefaults.standard.set(newValue, forKey: Constantss.deviceToken)
            UserDefaults.standard.synchronize()
        }
        get {
            UserDefaults.standard.value(forKey: Constantss.deviceToken) as? String
        }
    }
    
    static var token:String? {
        set {
            UserDefaults.standard.set(newValue, forKey: Constantss.apiToken)
            UserDefaults.standard.synchronize()
        }
        get {
            UserDefaults.standard.value(forKey: Constantss.apiToken) as? String
            
        }
    }
    
   
    
    static var userID:Int? {
        set {
            UserDefaults.standard.set(newValue, forKey: "userID")
        }
        get {
            return UserDefaults.standard.integer(forKey: "userID")
            
        }
    }
    
    static var saveDailyGoals:Bool {
        set {
            UserDefaults.standard.set(newValue, forKey: "saveDailyGoals")
        }
        get {
            return UserDefaults.standard.bool(forKey: "saveDailyGoals")
            
        }
    }
    
    static var getUserData:LoginData? {
        set {
            UserDefaults.standard.set(try? PropertyListEncoder().encode(newValue), forKey:"userDetails")
            UserDefaults.standard.synchronize()
            
        }
        get {
            if let data = UserDefaults.standard.value(forKey:"userDetails") as? Data {
                let userData = try? PropertyListDecoder().decode(LoginData.self, from: data)
                return userData
            }
            else{
                return nil
            }
        }
    }
    
}


struct Constantss {
    static let networkError = "500 Internal Server Error"
//    "Please check your internet!"
    static let deviceToken = "device_token"
    static let token = "token"
    static let userId = "userId"
    static let autoLogin = "autoLogin"
    static let apiToken = "auth_token"

}
struct ApiResponseModel<T: Decodable> : Decodable{
    var data:T?
    var message:String?
    var status:Int?
    var code:Int?
    var isSave :String?
    var last_page: Bool?
    var is_follow:String?
    var auth_token:String?
    var onboardingData: OnboardingData?

//    var user: User?
    var verified:Bool?
//    var userdata: Userdata?
    var notificationCount:String?
    var messageCount:String?

  
}

//
//  Constants.swift
//  SportCasnio
//
//  Created by dr mac on 23/2/24.
//

import Foundation

struct Constants {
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
    var isSave :String?
    var last_page: Bool?
    var is_follow:String?
    var user: User?
    var verified:Bool?
    var userdata: Userdata?
    var notificationCount:String?
    var messageCount:String?

  
}

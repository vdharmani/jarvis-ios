//
//  LocationVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 31/03/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol LocationProtocol :AnyObject{
    func addOtherLocationSuccess()
    func getLocationTypeSuccess()
    func tokenNil()
    func addUserLocationSpecificTypeSuccess()
    func deleteAddressSucess()
    func makeAddressDefaultSuccess()

}

class LocationVM{
    weak var observer:LocationProtocol?
    var getLoccationData :[getLocationData]?
    init(observer: LocationProtocol?) {
        self.observer = observer
    }
    
    //MARK: AddOtherLocation Type---------------------
    
    func addOtherLocationType(name:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.name = name
                    SVProgressHUD.show()
                    UserApiModel().addOtherLoactionApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userModel = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userModel?.code == 200 {
                                    self.observer?.addOtherLocationSuccess()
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
    
    // MARK: GetLoctionType---------------------------
    
    func getLocationTypeApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    UserApiModel().getLocationType(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(getLocationModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.getLoccationData = userDict?.data ?? []
                                    self.observer?.getLocationTypeSuccess()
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
    
    // MARK: AddUserLocationSpecificType-------------------------
    
    func addUserLocationSpecificType(name:String,latitude:String,longitude:String,city:String,state:String,district:String,zipcode:String,country:String,full_address:String,user_loc_type_id:String,country_code:String,is_default:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.name = name
                    signModel.latitude = latitude
                    signModel.longitude = longitude
                    signModel.city = city
                    signModel.state = state
                    signModel.district = district
                    signModel.zipcode = zipcode
                    signModel.country = country
                    signModel.full_address = full_address
                    signModel.user_loc_type_id = user_loc_type_id
                    signModel.country_code = country_code
                    signModel.is_default = is_default
                    SVProgressHUD.show()
                    UserApiModel().addUserLocationToSpecificTypeApi(model: signModel) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(ProfileModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.addUserLocationSpecificTypeSuccess()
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
    
    // MARK: deleteSpecificAddressAPi----------------------
    
    func deleteSpecificAddressApi(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.deleteLocationById)\(id)"
                    UserApiModel().deleteSpecificAddressApi(model: signModel, finalurl: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(getLocationModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.deleteAddressSucess()
                                }else if userDict?.code == 401 || userDict?.code == 403{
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
    
    //MARK: Make Default Location ADDRESS API------------------------------
    
    
    func makeDefaultAddressApi(id:String,user_loc_type_id:String,is_default:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.user_loc_type_id = user_loc_type_id
                    signModel.is_default = "1"
                    SVProgressHUD.show()
                    let finalUrl = "\(Constant.baseUrl + ApiName.makeLocationDefault)\(id)"
                    UserApiModel().makeLocationAddressDefaultApi(model: signModel, finalurl: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                let userDict = try? JSONDecoder().decode(makeLocationDefaultModel.self, from: parsedData)
                                if userDict?.code == 200 {
                                    self.observer?.makeAddressDefaultSuccess()
                                }else if userDict?.code == 401 || userDict?.code == 403{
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




//MARK: getLocationModel ----------

struct getLocationModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [getLocationData]?
}

struct getLocationData: Codable {
    var id, userID: Int?
       var locations: [String: [Work]] // Dictionary to store dynamic location types

       enum CodingKeys: String, CodingKey {
           case id
           case userID = "user_id"
       }

       init(from decoder: Decoder) throws {
           let container = try decoder.container(keyedBy: CodingKeys.self)
           id = try container.decodeIfPresent(Int.self, forKey: .id)
           userID = try container.decodeIfPresent(Int.self, forKey: .userID)

           let fullContainer = try decoder.container(keyedBy: DynamicCodingKeys.self)
           var tempLocations = [String: [Work]]()

           for key in fullContainer.allKeys {
               let keyName = key.stringValue
               if keyName != "id" && keyName != "user_id" {
                   tempLocations[keyName] = try fullContainer.decodeIfPresent([Work].self, forKey: key) ?? []
               }
           }
           locations = tempLocations
       }
}

struct Work: Codable {
    var id: Int?
    var name, latitude, longitude: String?
    var userID: Int?
    var city, state, district, zipcode: String?
    var country, fullAddress: String?
    var userLOCTypeID: Int?
    var typeName: String?
    var isOther, isDefault: Int?
    var timestamp: String?

    enum CodingKeys: String, CodingKey {
        case id, name, latitude, longitude
        case userID = "user_id"
        case city, state, district, zipcode, country
        case fullAddress = "full_address"
        case userLOCTypeID = "user_loc_type_id"
        case typeName = "type_name"
        case isOther = "is_other"
        case isDefault = "is_default"
        case timestamp
    }
}

// MARK: - Dynamic Coding Keys
struct DynamicCodingKeys: CodingKey {
    var stringValue: String
    init?(stringValue: String) {
        self.stringValue = stringValue
    }

    var intValue: Int? { nil }
    init?(intValue: Int) { nil }
}

struct makeLocationDefaultModel: Codable {
    var code, status: Int?
    var message: String?
    var data: makeLocationDefaultData?
}

// MARK: - DataClass
struct makeLocationDefaultData: Codable {
    var id: Int?
    var name, latitude, longitude: String?
    var userID: Int?
    var city, state, district, zipcode: String?
    var country, fullAddress: String?
    var userLOCTypeID: Int?
    var typeName: String?
    var isOther, isDefault: Int?
    var timestamp: String?

    enum CodingKeys: String, CodingKey {
        case id, name, latitude, longitude
        case userID = "user_id"
        case city, state, district, zipcode, country
        case fullAddress = "full_address"
        case userLOCTypeID = "user_loc_type_id"
        case typeName = "type_name"
        case isOther = "is_other"
        case isDefault = "is_default"
        case timestamp
    }
}

//
//  AFClass.swift
//  Take Off
//
//  Created by dr mac on 11/12/24.
//

import Foundation
import UIKit
import Alamofire
import SVProgressHUD
//import NVActivityIndicatorView

class AFWrapperClass{
    
    static let sharedInstance = AFWrapperClass()
    
    func requestPostWithMultiFormData(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void){
        print(params,"Param ====>")
        print(strURL,"URL ====>")
        print(headers,"Headers====>")
        AF.request(strURL, method: .post, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
            if response.response?.statusCode == 401 {
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = scene.windows.first {
                    DataManager.token = nil
                    let nav = UINavigationController(rootViewController: LoginVC())
                    nav.isNavigationBarHidden = true
                    window.rootViewController = nav
                    window.makeKeyAndVisible()
                }
                return
            }
            switch response.result {
            case .success(let value):
                if let JSON = value as? [String: Any] {
                    success(JSON as NSDictionary)
                }
            case .failure(let error):
                let error : NSError = error as NSError
                failure(error)
            }
        }
    }
    
    func requestPOSTSURL(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void){
        print(params,"Param ====>")
        print(strURL,"URL ====>")
        print(DataManager.token,"token ====>")
        print(headers)

        AF.request(strURL, method: .post, parameters: params, encoding: JSONEncoding.default, headers: headers)
            .responseJSON { (response) in
                if response.response?.statusCode == 401 {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = scene.windows.first {
                        DataManager.token = nil
                        let nav = UINavigationController(rootViewController: LoginVC())
                        nav.isNavigationBarHidden = true
                        window.rootViewController = nav
                        window.makeKeyAndVisible()
                    }
                    return
                }

                switch response.result {
                case .success(let value):
                    if let JSON = value as? [String: Any] {
                        success(JSON as NSDictionary)
                    }
                    
                case .failure(let error):
                    let error : NSError = error as NSError
                    failure(error)
                }
            }
    }
    
    func googleApi(locationCodinate : [Double],type:String,nextPageToken:String?, success:@escaping (NSDictionary?,String?) -> Void){
//        var url = "https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=\(String(describing: locationCodinate.first ?? 0.0)),\(String(describing: locationCodinate.last ?? 0.0))&keyword=\(type)&radius=1000000&types=restaurant&fields=geometry,name,place_id,type,vicinity&key=AIzaSyDhfc70KyVWFc4F72UkXMKAsh0Qa0uTxmo"
//        url = url.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""
//        print(url)
//        AF.request(url, method: .post, parameters: nil, encoding: JSONEncoding.default, headers: nil)
//            .responseJSON { (response) in
//                switch response.result {
//                case .success(let value):
//                    if let JSON = value as? [String: Any] {
//                        success(JSON as NSDictionary, nil)
//                    }
//
//                case .failure(let error):
//                    let error : NSError = error as NSError
//                    success(nil, error.description)
//                }
//            }
    }
    
    func googleFindPlaceApi(type:String, success:@escaping (NSDictionary?,String?) -> Void){
        var url = "https://maps.googleapis.com/maps/api/place/findplacefromtext/json?input=\(type)&inputtype=textquery&type=restaurant,cafe,food,bar,bakery,night_club&fields=place_id,formatted_address,name,geometry,type,photo&key=AIzaSyDhfc70KyVWFc4F72UkXMKAsh0Qa0uTxmo"
        url = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        print(url)
        AF.request(url, method: .post, parameters: nil, encoding: JSONEncoding.default, headers: nil)
            .responseJSON { (response) in
                if response.response?.statusCode == 401 {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = scene.windows.first {
                        DataManager.token = nil
                        let nav = UINavigationController(rootViewController: LoginVC())
                        nav.isNavigationBarHidden = true
                        window.rootViewController = nav
                        window.makeKeyAndVisible()
                    }
                    return
                }

                switch response.result {
                case .success(let value):
                    if let JSON = value as? [String: Any] {
                        success(JSON as NSDictionary, nil)
                    }
                    
                case .failure(let error):
                    let error : NSError = error as NSError
                    success(nil, error.description)
                }
            }
    }
    
    func requestUrlEncodedPOSTURL(_ strURL : String, params : [String : Any], success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void){
        let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed)
        AF.request(urlwithPercentEscapes!, method: .post, parameters: params, encoding: URLEncoding.default, headers: ["Content-Type":"application/x-www-form-urlencoded"])
            .responseJSON { (response) in
                if response.response?.statusCode == 401 {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = scene.windows.first {
                        DataManager.token = nil
                        let nav = UINavigationController(rootViewController: LoginVC())
                        nav.isNavigationBarHidden = true
                        window.rootViewController = nav
                        window.makeKeyAndVisible()
                    }
                    return
                }

                switch response.result {
                case .success(let value):
                    if let JSON = value as? [String: Any] {
                        if response.response?.statusCode == 200{
                            success(JSON as NSDictionary)
                        }else if response.response?.statusCode == 400{
                            let error : NSError = NSError(domain: "invalid user details", code: 400, userInfo: [:])
                            failure(error)
                        }
                    }
                case .failure(let error):
                    let error : NSError = error as NSError
                    failure(error)
                }
            }
    }
    
    func requestGETURL(_ strURL: String, params : [String : AnyObject]?,headers : HTTPHeaders?,  success:@escaping (AnyObject) -> Void, failure:@escaping (NSError) -> Void) {
        print(DataManager.token,"token ====>")
        print(strURL,"URL ====>")

        let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed)
        AF.request(urlwithPercentEscapes!, method: .get, parameters: nil, encoding: JSONEncoding.default,headers: headers)
        
            .responseJSON { (response) in
                if response.response?.statusCode == 401 {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = scene.windows.first {
                        DataManager.token = nil
                        let nav = UINavigationController(rootViewController: LoginVC())
                        nav.isNavigationBarHidden = true
                        window.rootViewController = nav
                        window.makeKeyAndVisible()
                    }
                    return
                }

                switch response.result {
                case .success(let value):
                    if let JSON = value as? Any {
                        success(JSON as AnyObject)
                        print(JSON)
                    }
                case .failure(let error):
                    let error : NSError = error as NSError
                    failure(error)
                }
            }
    }
    
    
    func requestDeleteURL(_ strURL: String, params : [String : AnyObject]?,headers : HTTPHeaders?,  success:@escaping (AnyObject) -> Void, failure:@escaping (NSError) -> Void) {
        print(DataManager.token,"token ====>")
        print(strURL,"URL ====>")

        let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed)
        AF.request(urlwithPercentEscapes!, method: .delete, parameters: nil, encoding: JSONEncoding.default,headers: headers)
        
            .responseJSON { (response) in
                if response.response?.statusCode == 401 {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = scene.windows.first {
                        DataManager.token = nil
                        let nav = UINavigationController(rootViewController: LoginVC())
                        nav.isNavigationBarHidden = true
                        window.rootViewController = nav
                        window.makeKeyAndVisible()
                    }
                    return
                }
                
                switch response.result {
                case .success(let value):
                    if let JSON = value as? Any {
                        success(JSON as AnyObject)
                        print(JSON)
                    }
                case .failure(let error):
                    let error : NSError = error as NSError
                    failure(error)
                }
            }
    }
    
    
    func upload(strURL: String, params: [String: Any],headers : HTTPHeaders?, showloader:Bool = true ,completion:@escaping([String:Any]?,String?) -> Void) {
        print(params,"Param ====>")
        print(strURL,"URL ====>")
        print(DataManager.token,"token ====>")
        if showloader{
            SVProgressHUD.show()
        }
        let headers: HTTPHeaders = headers ?? HTTPHeaders()
        AF.upload(multipartFormData: { multiPart in
            for (key, value) in params {
                if let temp = value as? String {
                    multiPart.append(temp.data(using: .utf8)!, withName: key)
                }
                if let temp = value as? [Data] {
                    for i in 0..<temp.count{
                        multiPart.append(temp[i] as! Data, withName: "profile_image[\(i)]", fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                    }

                }
                if let image = value as? Data{
                    multiPart.append(image, withName: key, fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                }
            }
            print(multiPart)
        } ,to: strURL, usingThreshold: UInt64.init(), method: .post, headers: headers)
        .uploadProgress(queue: .main, closure: { progress in
            print("Upload Progress: \(progress.fractionCompleted)")
            
        })
        .responseJSON(completionHandler: { data in
            if showloader{
                SVProgressHUD.dismiss()
            }
            if data.response?.statusCode == 401 {
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = scene.windows.first {
                    DataManager.token = nil
                    let nav = UINavigationController(rootViewController: LoginVC())
                    nav.isNavigationBarHidden = true
                    window.rootViewController = nav
                    window.makeKeyAndVisible()
                }
                return
            }

            switch data.result {
            case .success(let value):
                if let JSON = value as? [String:Any] {
                    completion(JSON,nil)
                }
                print(value,"value")

            case .failure(let error):
                print(error,"error")
                completion(nil,"Please check your internet")
            }
        })
    }
    
    func sendMessage(strURL: String, params: [String: Any], completion:@escaping([String:Any]?,String?) -> Void) {
        print(params,"Param ====>")
        print(strURL,"URL ====>")
        print(DataManager.token,"token ====>")

        let headers: HTTPHeaders = [
            "Token":DataManager.token ?? ""
        ]
        AF.upload(multipartFormData: { multiPart in
            for (key, value) in params {
                if let temp = value as? String {
                    multiPart.append(temp.data(using: .utf8)!, withName: key)
                }
                if let temp = value as? Data {
                    if  key == "document" {
                      multiPart.append(temp, withName: "document", fileName: "\(UUID().uuidString).mp4", mimeType: "video/mp4")
                    }else{
                        multiPart.append(temp, withName: key, fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                    }
                }
                if let temp = value as? [Data] {
                    if key == "chat_images" {
                        for i in 0..<temp.count {
                            multiPart.append(temp[i] as! Data, withName: "\(key)[\(i)]", fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                        }
                        if let image = value as? Data {
                            multiPart.append(image, withName: key, fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                        }
                    } else {
                        for i in 0..<temp.count {
                            multiPart.append(temp[i] as! Data, withName: "\(key)[\(i)]", fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                        }
                        if let image = value as? Data {
                            multiPart.append(image, withName: key, fileName: "\(UUID().uuidString).png", mimeType: "image/png")
                        }
                    }
                }
                
            }
            print(multiPart)
        } ,to: strURL, usingThreshold: UInt64.init(), method: .post, headers: headers)
        .uploadProgress(queue: .main, closure: { progress in
            print("Upload Progress: \(progress.fractionCompleted)")
            SVProgressHUD.show()
        })
        .responseJSON(completionHandler: { data in
            if data.response?.statusCode == 401 {
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = scene.windows.first {
                    DataManager.token = nil
                    let nav = UINavigationController(rootViewController: LoginVC())
                    nav.isNavigationBarHidden = true
                    window.rootViewController = nav
                    window.makeKeyAndVisible()
                }
                return
            }

            SVProgressHUD.dismiss()
            switch data.result {
            case .success(let value):
                if let JSON = value as? [String:Any] {
                    completion(JSON,nil)
                }
            case .failure(let error):
                completion(nil,"Please check your internet")
            }
        })
    }

    func svprogressHudShow(view:UIViewController?) -> Void{
        SVProgressHUD.setBackgroundColor(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0))
        SVProgressHUD.show()
        SVProgressHUD.setDefaultAnimationType(SVProgressHUDAnimationType.native)
        SVProgressHUD.setForegroundColor(.white)
        SVProgressHUD.setRingThickness(4)
    }
    
    func svprogressHudDismiss(view:UIViewController) -> Void{
        SVProgressHUD.dismiss();
    }
    
}


////
////  AFWrapperClass.swift
////  Hailup
////
////  Created by Dharmani Apps on 17/01/24.
////
//
//import Foundation
//import UIKit
//import Alamofire
//import SVProgressHUD
//
//class AFWrapperClass {
//    
//    func isConnectedToInternet() -> Bool {
//        return NetworkReachabilityManager()?.isReachable ?? false
//    }
//    
//    static let shared = AFWrapperClass()
//    
//    func requestPOSTSURLsssss(_ strURL : String, params : Parameters?, token: String?, isImage: Bool = true, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void){
//        
//        let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed)
//
//        let url = URL(string: strURL)
//        var urlRequest = URLRequest(url: url!, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: 10.0 * 1000)
//        urlRequest.httpMethod = "POST"
//        urlRequest.addValue("application/form-data", forHTTPHeaderField: "Content-Type")
//       
//        print(params,"CheckParams")
//        urlRequest.addValue(token ?? "", forHTTPHeaderField: "authorization")
//        print("AppDefaults.token : \(token)")
//        AF.upload(multipartFormData: { multiPart in
//            if params != nil {
//                for (key, value) in params!{
//                    print(key)
////                    if let temp = value as? [SignupImagesModels] {
////                        temp.enumerated().forEach { index, imgData in
////                            print("UUID().uuidString", UUID().uuidString)
////                            if let data = imgData.data {
////                                multiPart.append(data, withName: "\(key)[\(index)]", fileName: UUID().uuidString, mimeType: "image/jpeg")
////                            }
////                        }
////                    } else
//                    if let temp = value as? Data {
//                        if (isImage) == true {
//                            multiPart.append(temp, withName: key)
//                            multiPart.append(temp, withName: key, fileName: "profile.jpg", mimeType: "image/jpeg")
//                        } else if isImage == false {
//                            multiPart.append(temp, withName: key)
//                            //                            multiPart.append(temp, withName: key, fileName: "profileimg.jpg", mimeType: "image/jpeg")
//                            multiPart.append(temp, withName: key, fileName: "album_file.mp4", mimeType: "mp4")
//                            
//                        }
//                    }
//                    else if let temp = value as? [Data] {
//                        temp.enumerated().forEach { index, imgData in
//                            print("UUID().uuidString", UUID().uuidString)
//                            multiPart.append(imgData, withName: "\(key)[\(index)]", fileName: UUID().uuidString, mimeType: "image/jpeg")
//                        }
//                    }
//                    else {
//                        if let temp = value as? String {
//                            print("string value \(key) *** \(value)")
//                            multiPart.append(temp.data(using: .utf8)!, withName: key)
//                        } else if let temp = value as? Int {
//                            print("int value \(key) *** \(value)")
//                            
//                            multiPart.append("\(temp)".data(using: .utf8)!, withName: key)
//                        }
//                    }
//                    
//                }
//            }
//        }, with: urlRequest)
//        .uploadProgress(queue: .main, closure: { progress in
//            print("Upload Progress: \(progress.fractionCompleted)")
//        })
//        .responseJSON(completionHandler: { data in
//            switch data.result {
//            case .success(let value):
//                if let JSON = value as? NSDictionary {
//                    if JSON["status"] as? Int == 401 {
//                        UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
//                        let nav = UINavigationController(rootViewController: SignUpVC())
//                        DataManager.userName = nil
//                        DataManager.email = nil
//                        DataManager.image = nil
//                        DataManager.token = nil
//                        nav.isNavigationBarHidden = true
//                        let window = UIApplication.shared.windows[0]
//                        window.rootViewController = nav
//                        window.makeKeyAndVisible()
//                      
//                        
////                        Constant.setLoginType()
//                    } else {
//                        success(JSON)
//                    }
//
////                    success(JSON)
//                }
//            case .failure(let error):
//                failure(error as NSError)
//            }
//        })
//    }
//    
//    func sendPOSTRequestURL(_ strURL : String, params : Parameters?, thumbnailKey: String, videoKey: String, token: String?, isImage: Bool = true, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void){
//        let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed)
////        print("Param  ====> ",params, "URL ===> ",strURL, "Token ===> ",AppDefaults.token ?? "")
////        let auth = UserAppDefaults.getUserLoginData()?.data?.auth_token ?? ""
//        let url = URL(string: strURL)
//        var urlRequest = URLRequest(url: url!, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: 10.0 * 1000)
//        urlRequest.httpMethod = "POST"
//        urlRequest.addValue("application/form-data", forHTTPHeaderField: "Content-Type")
//        urlRequest.addValue(token ?? "", forHTTPHeaderField: "authorization")
//        print("AppDefaults.token : \(token ?? "")")
//        AF.upload(multipartFormData: { multiPart in
//            if params != nil {
//                for (key, value) in params!{
//                    print(key)
//                    if let temp = value as? Data {
//                        if key == thumbnailKey {
//                            multiPart.append(temp, withName: key)
//                            multiPart.append(temp, withName: key, fileName: "profile.jpg", mimeType: "image/jpeg")
//                        } else if key == videoKey {
//                            multiPart.append(temp, withName: key)
//                            multiPart.append(temp, withName: key, fileName: "album_file.mp4", mimeType: "mp4")
//                        }
//                    }
//                    else if let temp = value as? [Data] {
//                        temp.enumerated().forEach { index, imgData in
//                            print("UUID().uuidString", UUID().uuidString)
//                            multiPart.append(imgData, withName: "\(key)[\(index)]", fileName: UUID().uuidString, mimeType: "image/jpeg")
//                        }
//                    }
//                    else {
//                        if let temp = value as? String {
//                            print("string value \(key) *** \(value)")
//                            multiPart.append(temp.data(using: .utf8)!, withName: key)
//                        } else if let temp = value as? Int {
//                            print("int value \(key) *** \(value)")
//                            multiPart.append("\(temp)".data(using: .utf8)!, withName: key)
//                        }
//                    }
//                    
//                }
//            }
//        }, with: urlRequest)
//        .uploadProgress(queue: .main, closure: { progress in
//            print("Upload Progress: \(progress.fractionCompleted)")
//        })
//        .responseJSON(completionHandler: { data in
//            switch data.result {
//            case .success(let value):
//                if let JSON = value as? NSDictionary {
//                    if JSON["status"] as? Int == 401 {
//                        UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
//                        let nav = UINavigationController(rootViewController: SignUpVC())
//                        DataManager.userName = nil
//                        DataManager.email = nil
//                        DataManager.image = nil
//                        DataManager.token = nil
//                        nav.isNavigationBarHidden = true
//                        let window = UIApplication.shared.windows[0]
//                        window.rootViewController = nav
//                        window.makeKeyAndVisible()
//                    } else {
//                        success(JSON)
//                    }
//
////                    success(JSON)
//                }
//            case .failure(let error):
//                failure(error as NSError)
//            }
//        })
//    }
//    
//    
//    func requestPOSTURL(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping ([String: Any]) -> Void, failure:@escaping (NSError) -> Void){
//        
//        if isConnectedToInternet()  {
//            print("Param ====>", params ?? [String : Any]())
//            print("URL ====>", strURL)
//            print("authorization ====>", headers)
//            guard let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed) else { return }
//            AF.request(urlwithPercentEscapes, method: .post, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//                switch response.result {
//                case .success(let value):
//                    if let JSON = value as? [String: Any] {
//                        if JSON["status"] as? Int == 401 {
//                            UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
//                            let nav = UINavigationController(rootViewController: SignUpVC())
//                            DataManager.userName = nil
//                            DataManager.email = nil
//                            DataManager.image = nil
//                            DataManager.token = nil
//                            nav.isNavigationBarHidden = true
//                            let window = UIApplication.shared.windows[0]
//                            window.rootViewController = nav
//                            window.makeKeyAndVisible()
//                        } else {
//                            success(JSON)
//                        }
//                    }
//                case .failure(let error):
//                    let error : NSError = error as NSError
//                    failure(error)
//                }
//            }
//        } else {
//            SVProgressHUD.dismiss()
////            Alerts.alert(message: "No Internet connection")
//        }
////        print("Param ====>", params ?? [String : Any]())
////        print("URL ====>", strURL)
////        print("authorization ====>", headers)
////        guard let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed) else { return }
////        AF.request(urlwithPercentEscapes, method: .post, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
////            switch response.result {
////            case .success(let value):
////                if let JSON = value as? [String: Any] {
////                    success(JSON)
////                }
////            case .failure(let error):
////                let error : NSError = error as NSError
////                failure(error)
////            }
////        }
//    }
//    
// 
//    func requestPutURL(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping ([String: Any]) -> Void, failure:@escaping (NSError) -> Void){
//        print("Param ====>", params ?? [String : Any]())
//        print("URL ====>", strURL)
//        guard let urlwithPercentEscapes = strURL.addingPercentEncoding( withAllowedCharacters: CharacterSet.urlQueryAllowed) else { return }
//        AF.request(urlwithPercentEscapes, method: .put, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? [String: Any] {
//                    if JSON["status"] as? Int == 401 {
//                        UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
//                        let nav = UINavigationController(rootViewController: SignUpVC())
//                        DataManager.userName = nil
//                        DataManager.email = nil
//                        DataManager.image = nil
//                        DataManager.token = nil
//                        nav.isNavigationBarHidden = true
//                        let window = UIApplication.shared.windows[0]
//                        window.rootViewController = nav
//                        window.makeKeyAndVisible()
//                    }else{
//                        success(JSON)
//                    }
//                }
//            case .failure(let error):
//                let error : NSError = error as NSError
//                failure(error)
//            }
//        }
//    }
//    
//    func requestGETURL(_ strURL: String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping ([String: Any]) -> Void, failure:@escaping (NSError) -> Void) {
//        
//        if isConnectedToInternet() {
//            let urlwithPercentEscapes = strURL.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)
//            print("URL******", strURL )
//            print("headers******", headers)
//            print("parms==\(params)")
//           
//            AF.request(urlwithPercentEscapes!, method: .get, parameters: params, encoding: URLEncoding.default , headers: headers)
//                .responseJSON { (response) in
//                    switch response.result {
//                    case .success(let value):
//                        if let JSON = value as? [String: Any] {
//                            if JSON["status"] as? Int == 401 {
//                                
//                                UserDefaults.standard.set(0, forKey: "selectedMenuIndex")
//                                let nav = UINavigationController(rootViewController: SignUpVC())
//                                DataManager.userName = nil
//                                DataManager.email = nil
//                                DataManager.image = nil
//                                DataManager.token = nil
//                                nav.isNavigationBarHidden = true
//                                let window = UIApplication.shared.windows[0]
//                                window.rootViewController = nav
//                                window.makeKeyAndVisible()
//                            } else {
//                                success(JSON)
//                                print(success(JSON),"Response")
//                            }
//                        }
//                    case .failure(let error):
//                        let error : NSError = error as NSError
//                        failure(error)
//                    }
//                }
//            
//        } else {
//            SVProgressHUD.dismiss()
////            Alerts.alert(message: "No Internet connection")
//        }
//        
////        let urlwithPercentEscapes = strURL.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)
////        print("URL******", strURL )
////        print("headers******", headers)
////        print("parms==\(params)")
////        AF.request(urlwithPercentEscapes!, method: .get, parameters: params, encoding: URLEncoding.default , headers: headers)
////            .responseJSON { (response) in
////                switch response.result {
////                case .success(let value):
////                    if let JSON = value as? [String: Any] {
////                        if JSON["code"] as? Int == 401 {
////                            
////                            Constant.setLoginType()
////                        } else {
////                            success(JSON)
////                        }
////                    }
////                case .failure(let error):
////                    let error : NSError = error as NSError
////                    failure(error)
////                }
////            }
////        
//        
//        
//    }
//    
//    
//    func requestPostWithMultiFormData(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void) {
//        print(params,"Param ====>")
//        print(strURL,"URL ====>")
//        AF.request(strURL, method: .post, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? [String: Any] {
//                    success(JSON as NSDictionary)
//                }
//            case .failure(let error):
//                let error : NSError = error as NSError
//                failure(error)
//            }
//        }
//    }
//    
//    func requestdeleteUserlist(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void) {
//        print(params,"Param ====>")
//        print(strURL,"URL ====>")
//        AF.request(strURL, method: .delete, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? [String: Any] {
//                    success(JSON as NSDictionary)
//                }
//            case .failure(let error):
//                let error : NSError = error as NSError
//                failure(error)
//            }
//        }
//    }
//    
//    
//    func requestuserOnlineOffline(_ strURL : String, params : [String : Any]?, headers : HTTPHeaders?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void) {
//        print(params,"Param ====>")
//        print(strURL,"URL ====>")
//        AF.request(strURL, method: .put, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? [String: Any] {
//                    success(JSON as NSDictionary)
//                }
//            case .failure(let error):
//                let error : NSError = error as NSError
//                failure(error)
//            }
//        }
//    }
//    
//    func requestPostWithMultiFormDataaa(_ strURL: String, params: [String: Any]?, headers: HTTPHeaders?, success: @escaping (NSDictionary) -> Void, failure: @escaping (Error) -> Void) {
//        print(params, "Param ====>")
//        print(strURL, "URL ====>")
//        
//        AF.request(strURL, method: .post, parameters: params, encoding: URLEncoding.default, headers: headers).responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? [String: Any] {
//                    success(JSON as NSDictionary)
//                } else {
//                    // Handle case when response value cannot be cast to [String: Any]
//                    let error = NSError(domain: "ResponseError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to parse response as JSON"])
//                    failure(error)
//                }
//            case .failure(let error):
//                failure(error)
//            }
//        }
//    }
//
//    
//    
//    func requestGETURL(_ strURL: String, params : [String : AnyObject]?, success:@escaping (NSDictionary) -> Void, failure:@escaping (NSError) -> Void) {
//        let urlwithPercentEscapes = strURL.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)
//        print(strURL, "URL******")
//        AF.request(urlwithPercentEscapes!, method: .get, parameters: params, encoding: URLEncoding.default , headers: ["Content-Type":"application/json","Authorization":"AppDefaults.token" ?? ""])
//            .responseJSON { (response) in
////                print("AppDefaults.token  : \(AppDefaults.token ?? "")")
//                switch response.result {
//                case .success(let value):
//                    if let JSON = value as? [String: Any] {
//                        let status = JSON["status"]
//                        if (status as? Int == 401) || (status as? String == "401") {
////                            if AppDefaults.loginRole == 1 {
////                                AppDefaults.token = nil
////                                AppDefaults.loginRole = nil
////                                //                                AppDefaults.removeCompanyProfileData()
////                                ShowBanner.show(title: "Your session is expired. We will logout your session from this device.")
////                                Singleton.shared.setLoginScreen()
////                            } else if AppDefaults.loginRole == 2 {
////                                AppDefaults.token = nil
////                                AppDefaults.loginRole = nil
////                                //                                AppDefaults.removeLabourProfileData()
////                                ShowBanner.show(title: "Your session is expired. We will logout your session from this device.")
////                                Singleton.shared.setLoginScreen()
////                            }
//                        }
//                        success(JSON as NSDictionary)
//                    }
//                case .failure(let error):
//                    let error : NSError = error as NSError
//                    failure(error)
//                }
//            }
//    }
//    
//    func svprogressHudShow(view:UIViewController) -> Void{
//        SVProgressHUD.setBackgroundColor(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0))
//        SVProgressHUD.show()
//        SVProgressHUD.setDefaultAnimationType(SVProgressHUDAnimationType.native)
//        //        SVProgressHUD.setForegroundColor(colorsApp.appColor.bordercolor)
//        SVProgressHUD.setDefaultMaskType(SVProgressHUDMaskType.clear)
//        SVProgressHUD.setRingThickness(4)
//        //
//        DispatchQueue.main.async {
//            view.view.isUserInteractionEnabled = false;
//        }
//    }
//    
//    func svprogressHudDismiss(view:UIViewController) -> Void{
//        SVProgressHUD.dismiss();
//        view.view.isUserInteractionEnabled = true;
//    }
//    
//    func upload(strURL: String, params: [String: Any],completion:@escaping([String:Any]?,String?) -> Void) {
//        print("params = \(params)")
//        let headers: HTTPHeaders = [
//            "Content-type": "application/form-data",
//            "Authorization":"AppDefaults.token" ?? ""
//        ]
////        print("AppDefaults.token \(AppDefaults.token)")
//        AF.upload(multipartFormData: { multiPart in
//            for (key, value) in params {
//                if let temp = value as? String {
//                    multiPart.append(temp.data(using: .utf8)!, withName: key)
//                }
//                if let temp = value as? NSArray {
//                    var index  = 1
//                    for i in 0..<temp.count{
//                        multiPart.append(temp[i] as! Data, withName: "profile_image\(index)", fileName: "\(UUID()).jpg", mimeType: "image/jpg")
//                        index += 1
//                    }
//                    
//                }
//                if let image = value as? Data{
//                    multiPart.append(image, withName: "profile_image", fileName: "\(UUID()).jpg", mimeType: "image/jpg")
//                }
//            }
//            print(multiPart)
//            print(" multiPart = \(multiPart)")
//        } ,to: strURL, usingThreshold: UInt64.init(), method: .post, headers: headers)
//        .uploadProgress(queue: .main, closure: { progress in
//            print("Upload Progress: \(progress.fractionCompleted)")
//            SVProgressHUD.showProgress(Float(progress.fractionCompleted))
//        })
//        .responseJSON(completionHandler: { data in
//            print("dataIsHere >>>>>> ",data)
//            SVProgressHUD.dismiss()
//            switch data.result {
//            case .success(let value):
//                if let JSON = value as? [String:Any] {
//                    completion(JSON,nil)
//                }
//            case .failure(let error):
//                completion(nil,"Please check your internet")
//            }
//        })
//    }
//    
//    
//    
//    func uploadDoc(strURL: String, params: [String: Any],firstFile:Data?,secondFile:Data?,secondFileType:String?,firstFileType:String?,completion:@escaping([String:Any]?,String?) -> Void) {
//        print("params = \(params)")
//        let headers: HTTPHeaders = [
//            "Content-type": "application/form-data",
//            "Authorization":"AppDefaults.token" ?? ""
//        ]
////        print("AppDefaults.token \(AppDefaults.token)")
//        AF.upload(multipartFormData: { multiPart in
//            for (key, value) in params {
//                if let temp = value as? String {
//                    multiPart.append(temp.data(using: .utf8)!, withName: key)
//                }
//                
//            }
//            multiPart.append(firstFile ?? Data(), withName: "images[0]", fileName: "\(UUID().uuidString).\(firstFileType ?? "")", mimeType: firstFileType)
//            multiPart.append(secondFile ?? Data(), withName: "images[1]", fileName: "\(UUID().uuidString).\(secondFileType ?? "")", mimeType: secondFileType)
//            
//            print(multiPart)
//            print(" multiPart = \(multiPart)")
//        } ,to: strURL, usingThreshold: UInt64.init(), method: .post, headers: headers)
//        .uploadProgress(queue: .main, closure: { progress in
//            print("Upload Progress: \(progress.fractionCompleted)")
//            SVProgressHUD.showProgress(Float(progress.fractionCompleted))
//        })
//        .responseJSON(completionHandler: { data in
//            print("dataIsHere >>>>>> ",data)
//            SVProgressHUD.dismiss()
//            switch data.result {
//            case .success(let value):
//                if let JSON = value as? [String:Any] {
//                    completion(JSON,nil)
//                }
//            case .failure(let error):
//                completion(nil,"Please check your internet")
//            }
//        })
//    }
//    func requestImagePOSTSURL(_ strURL: String, params: Parameters?, imageKey: String, imageData: Data, success: @escaping (NSDictionary) -> Void, failure: @escaping (NSError) -> Void) {
//        print("print the chat params >>>>>>>>>",params)
//        guard let url = URL(string: strURL) else {
//            print("Invalid URL")
//            return
//        }
//        
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.addValue("multipart/form-data", forHTTPHeaderField: "Content-Type")
////        urlRequest.addValue(UserAppDefaults.getUserLoginData()?.data?.auth_token ?? "" , forHTTPHeaderField: "Authorization")
//        AF.upload(multipartFormData: { multiPart in
//            if let params = params {
//                for (key, value) in params {
//                    if let temp = value as? String {
//                        multiPart.append(temp.data(using: .utf8)!, withName: key)
//                    }
//                }
//            }
//            
//            multiPart.append(imageData, withName: imageKey, fileName: "\(UUID()).jpg", mimeType: "image/jpeg")
//            print(multiPart)
//        }, with: urlRequest)
//        .uploadProgress(queue: .main, closure: { progress in
//            print("Upload Progress: \(progress.fractionCompleted)")
//        })
//        .responseJSON { response in
//            switch response.result {
//            case .success(let value):
//                if let JSON = value as? NSDictionary {
//                    if let statusCode = response.response?.statusCode,statusCode == 401{
//                        print("Unauthorized - Navigate to login screen")
//                        }else{
//                            success(JSON)
//                        }
//                        
//                    }
//                case .failure(let error):
//                    if let statusCode = response.response?.statusCode,statusCode == 401{
//                        print("Unauthorized - Navigate to login screen")
//                    }else{
//                        failure(error as NSError)
//                    }
//                }
//            }
//        }
//    
//}
//
//
//
//class DataDecoder: NSObject {
//    class func decodeData<T>(_ data: Data?, type: T.Type) -> T? where T : Decodable {
//        guard let data = data else {
//            return nil
//        }
//        let decoder = JSONDecoder()
//        do {
//            let decodedData = try decoder.decode(type.self, from: data)
//            print("decodedData:-\(decodedData) ****&&&& \(data.count)")
//            return decodedData
//        } catch {
//            print("error***** \(error)")
//            return nil
//        }
//    }
//}

//
//  NetworkInterface.swift
//
//  Created by dr mac on 27/12/22.
//  Copyright © 2023 Gurdeep singh. All rights reserved.
//

import Foundation
import Alamofire
import SVProgressHUD

enum APIResult<T: Codable>:Codable {
    case success(data: APIResponse<T>)
    case failure(error: String)
}

public enum NetworkMethod: String, Sendable {
    case OPTIONS, GET, HEAD, POST, PUT, PATCH, DELETE, TRACE, CONNECT
}

struct Resource:Sendable{
    let method: NetworkMethod
    let parameters: [String : Sendable]?
}

protocol APIService {
    var path: String { get }
    var resource: Resource { get }
}
let sessionManager: Session = {
    //2
    let configuration = URLSessionConfiguration.af.default
    //3
    configuration.timeoutIntervalForRequest = 30
    configuration.waitsForConnectivity = true
    //4
    return Session(configuration: configuration)
}()


extension APIService {
    
    func request<T:Codable>(t: T.Type,showloader:Bool = true,token:String? = nil, result: @escaping (APIResult<T>) -> Void) {
        debugPrint("********************************* API Request **************************************")
        debugPrint("Request URL:\(path)")
        debugPrint("Request resource: \(resource)")
        debugPrint("Request headers : \(DataManager.token ?? "")")
        debugPrint("************************************************************************************")
        
        var tokenHeaders:HTTPHeaders = [:]
        if token == nil{
            tokenHeaders = ["Authorization": "Bearer \(DataManager.token ?? "")"]
        }
        else{
            tokenHeaders = ["x-api-key": token ?? ""]
        }
        if showloader {
            SVProgressHUD.show()
        }
        
        sessionManager.request(path, method: alamofireMethodForMethod(method: self.resource.method),parameters: self.resource.parameters, encoding: JSONEncoding.default, headers: tokenHeaders).responseData(completionHandler: { response in
            if showloader {
                SVProgressHUD.dismiss()
            }
            switch response.result {
            case .success(let data):
                if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? NSDictionary {
                    print(json,"\(self.path) API response ====>")
                }
                do {
                    let responseDetail = try JSONDecoder().decode(APIResponse<T>.self, from: data)
                   if responseDetail.status == 401{
                       self.setLoginRoot()
                       result(.failure(error: responseDetail.message ?? "Please try again error in the siri."))
                    }
                    else{
                        result(.success(data: responseDetail))
                    }
                }
                catch let error  {
                    print(error,"\(self.path) API error response ====>")
                    result(.failure(error: error.localizedDescription))
                }
                
                break
            case .failure(let error):
                if error.localizedDescription == "URLSessionTask failed with error: The network connection was lost."{
                    result(.failure(error: "Please try again error in the siri."))
                }
                else if  error.localizedDescription == "A server with the specified hostname could not be found."{
                    result(.failure(error: "Please try again error in the siri."))
                }
                else{
                    result(.failure(error: error.localizedDescription.replacingOccurrences(of: "URLSessionTask failed with error: The Internet connection appears to be offline.", with: "Please try again error in the siri.")))
                }
                break
            }
        })
    }
    
    func uploadRequest<T: Codable>(t: T.Type, showloader: Bool = true, result: @escaping (APIResult<T>) -> Void) {
        
        debugPrint("********************************* API Request **************************************")
        debugPrint("Request URL:\(path)")
        debugPrint("Request resource: \(resource)")
        debugPrint("Request headers : Bearer \(DataManager.token ?? "")")
        debugPrint("************************************************************************************")
        
        var tokenHeaders: HTTPHeaders = [:]
        tokenHeaders = ["Authorization": "Bearer \(DataManager.token ?? "")"]
        
        if showloader {
            SVProgressHUD.show()
        }
        
        // Prepare parameters for the form data (key-value pairs)
        let parameters: [String: Any] = self.resource.parameters ?? [:] // Replace this with actual form data if needed.
        
        // Assuming `resource.parameters` contains the form data in key-value pairs
        sessionManager.upload(multipartFormData: { multipartFormData in
            // Add form data parameters to the multipart form
            for (key, value) in parameters {
                if let value = value as? String {
                    multipartFormData.append(value.data(using: .utf8)!, withName: key)
                }
                else if let value = value as? Data {
                    multipartFormData.append(value, withName: key, fileName: "\(UUID().uuidString).png", mimeType: "image/jpeg")
                }
                else if let value = value as? URL {
                    multipartFormData.append(value, withName: key)
                }
                else  if let value = value as? Int {
                    multipartFormData.append("\(value)".data(using: .utf8)!, withName: key)
                }
            }
            
            // If you need to append files to the form data, you can do it like this:
            // Example: if you have an image to upload
            /*
             if let imageData = yourImageData {
             multipartFormData.append(imageData, withName: "image", fileName: "image.jpg", mimeType: "image/jpeg")
             }
             */
            
        }, to: path, method: alamofireMethodForMethod(method: self.resource.method), headers: tokenHeaders)
        .responseData { response in
            if showloader {
                SVProgressHUD.dismiss()
            }
            
            switch response.result {
            case .success(let data):
                if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? NSDictionary {
                    print(json,"Api Response ====>")
                }
                do {
                    let responseDetail = try JSONDecoder().decode(APIResponse<T>.self, from: data)
                    if responseDetail.status == 401{
                        self.setLoginRoot()
                        result(.failure(error: responseDetail.message ?? "Please try again error in the siri."))
                     }
                     else{
                         result(.success(data: responseDetail))
                     }
                } catch let decodeError {
                    print(decodeError,"\(self.path) API error response ====>")
                    result(.failure(error: decodeError.localizedDescription))
                }
                
            case .failure(let error):
                if error.localizedDescription == "URLSessionTask failed with error: The network connection was lost."{
                    result(.failure(error: "Please try again error in the siri."))
                }
                else if  error.localizedDescription == "A server with the specified hostname could not be found."{
                    result(.failure(error: "Please try again error in the siri."))
                }
                else{
                    result(.failure(error: error.localizedDescription.replacingOccurrences(of: "URLSessionTask failed with error: The Internet connection appears to be offline.", with: "Please try again error in the siri.")))
                }
            }
        }
    }
    
    func setLoginRoot(){
        DataManager.token = nil
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window = scene.windows.first {

             window.rootViewController = LoginVC()
             window.makeKeyAndVisible()

             UIView.transition(
                 with: window,
                 duration: 0.3,
                 options: .transitionCrossDissolve,
                 animations: nil
             )
         }
    }
        
    private func alamofireMethodForMethod(method: NetworkMethod) -> HTTPMethod {
        return Alamofire.HTTPMethod(rawValue: method.rawValue)
    }
}

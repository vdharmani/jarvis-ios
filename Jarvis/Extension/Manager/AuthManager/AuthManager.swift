//
//  AuthManager.swift
//  Take Off
//
//  Created by dr mac on 11/12/24.
//

import Foundation
import FirebaseAuth
import SVProgressHUD

class AuthManager{
    
    static let shared = AuthManager()
    
    private let auth = Auth.auth()
    private var verificationId:String?
    
    func startAuth(phoneNumber: String, completion: @escaping (Bool) -> Void){
        SVProgressHUD.show()
        PhoneAuthProvider.provider().verifyPhoneNumber(phoneNumber, uiDelegate: nil){ [weak self] verificationId,error in
            print(phoneNumber as Any,"phoneNumber &&&&&&&&&&&&&&&&&&&&&&&&")
            
            print(verificationId as Any,"verificationId &&&&&&&&&&&&&&&&&&&&&&&&")
            SVProgressHUD.dismiss()

            guard let verificationId = verificationId, error == nil else{
                print("Error  ", error?.localizedDescription as Any )
                // ShowBanner.show(message: error?.localizedDescription ?? "")
                if error?.localizedDescription ?? "" == "TOO_SHORT"{
                    NotificationAlert.notificationAlert(titles: "TOO_SHORT")
                } else if error?.localizedDescription ?? "" == "TOO_LONG"{
                    NotificationAlert.notificationAlert(titles: "TOO_LONG")


                }
                else{
                    NotificationAlert.notificationAlert(titles: error?.localizedDescription ?? "")

                }
                return
            }
            self?.verificationId = verificationId
            print(verificationId as Any,"verificationId &&&&&&&&&&&&&&&&&&&&&&&&")
            
            completion(true)
            
        }
        
    }
    
    //    public func verifyCode(smsCode: String, completion: @escaping (Bool) -> Void){
    //        guard let smsCode = smsCode, !smsCode.isEmpty else {
    //            ShowBanner.show(message: "Please enter OTP")
    //            completion(false)
    //            return
    //        }
    //
    //        guard let verificationId = verificationId else {
    //            completion(false)
    //            return
    //        }
    //
    //        let credential = PhoneAuthProvider.provider().credential(withVerificationID: verificationId, verificationCode: smsCode)
    //        print(verificationId as Any,"verificationId &&&&&&&&&&&&&&&&&&&&&&&&")
    //        auth.signIn(with: credential){ result, error in
    ////            guard result != nil, error == nil else{
    ////                ShowBanner.show(message: "Please enter otp")
    ////                return
    ////            }
    //            if let error = error {
    //                ShowBanner.show(message: "Wrong OTP, please check again.")
    //                print("Error: ", error.localizedDescription)
    //                completion(false)
    //                return
    //            }
    //            completion(true)
    //
    //        }
    //    }
    
    public func verifyCode(smsCode: String, completion: @escaping (Bool) -> Void) {
        
        //            guard let smsCode = smsCode, !smsCode.isEmpty else {
        //                ShowBanner.show(message: "Please enter OTP")
        //                completion(false)
        //                return
        //            }
        guard let verificationId = verificationId else {
            completion(false)
            return
        }
        
        let credential = PhoneAuthProvider.provider().credential(withVerificationID: verificationId, verificationCode: smsCode)
        print(verificationId as Any, "verificationId &&&&&&&&&&&&&&&&&&&&&&&&")
        
        auth.signIn(with: credential) { result, error in
            if let error = error {
                NotificationAlert.notificationAlert(titles: "Invalid OTP. Please check and try again.")
                completion(false)
                return
            }
            
            completion(true)
        }
    }
    
}

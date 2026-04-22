//
//  Validations.swift
//  Take Off
//
//  Created by Dharmani Apps on 15/10/24.
//

import Foundation
import UIKit

//func showAlert(title: String, message: String) {
//    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
//    let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
//    alert.addAction(okAction)
//    self.present(alert, animated: true, completion: nil)
//
//}

func isValidEmail(_ email: String) -> Bool {
    let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
    let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
    return emailPred.evaluate(with: email)
}

func isPasswordValid(password: String, name: String) -> Bool {
    let lowercasePassword = password.lowercased()
    let lowercaseName = name.lowercased()
    
    // Check if the password contains the name
    if lowercasePassword.contains(lowercaseName) {
        return false
    }
    return true
}

func isValidUsername(_ name: String, forbiddenChars: String = "@#$%&*()^<>!±", lengthRange: Range<Int> = 3..<30) -> Bool {
    guard  lengthRange ~= name.count , name.first!.isLetter else { return false }
    return name.allSatisfy{ !forbiddenChars.contains($0) }
}

func isValidPhoneNumber(_ phoneNumber: String) -> Bool {
        let regEx = "^\\+(?:[0-9]?){6,14}[0-9]$"
        let phoneCheck = NSPredicate(format: "SELF MATCHES[c] %@", regEx)
        return phoneCheck.evaluate(with: phoneNumber)
    }

extension UIViewController {
    
    func initializeHideKeyboard(){
        //Declare a Tap Gesture Recognizer which will trigger our dismissMyKeyboard() function
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissMyKeyboard))
        
        //Add this tap gesture recognizer to the parent view
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissMyKeyboard(){
        //endEditing causes the view (or one of its embedded text fields) to resign the first responder status.
        //In short- Dismiss the active keyboard.
        view.endEditing(true)
    }
    
}



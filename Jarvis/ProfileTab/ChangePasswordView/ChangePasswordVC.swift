//
//  ChangePasswordVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class ChangePasswordVC: UIViewController {
    
    //MARK: - IB Outlets
    @IBOutlet weak var textCurrentPassword: UITextField!
    @IBOutlet weak var textNewPassword: UITextField!
    @IBOutlet weak var textReEnterNewPassword: UITextField!
    @IBOutlet weak var btnCurrentPassword: UIButton!
    @IBOutlet weak var btnNewPassword: UIButton!
    @IBOutlet weak var btnReEnterNewPassword: UIButton!
    var changePasswordVM:ChangePasswordVM?
    //MARK: - LifeCyle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setTextfieldDelegate()
        setButton()
        self.changePasswordVM = ChangePasswordVM(observer: self)
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    func setButton(){
        btnCurrentPassword.setImage(UIImage(named: "closeEye"), for: .normal)
        btnNewPassword.setImage(UIImage(named: "closeEye"), for: .normal)
        btnReEnterNewPassword.setImage(UIImage(named: "closeEye"), for: .normal)
        textNewPassword.isSecureTextEntry = true
        textCurrentPassword.isSecureTextEntry = true
        textReEnterNewPassword.isSecureTextEntry = true
    }
    
    func setTextfieldDelegate(){
        textCurrentPassword.delegate = self
        textNewPassword.delegate = self
        textReEnterNewPassword.delegate = self
        textNewPassword.tag = 2
        textReEnterNewPassword.tag = 3
        textCurrentPassword.tag = 1
    }
    //MARK: - Button Actions
    @IBAction func btnCurrentPasswordAction(_ sender: Any) {
        if btnCurrentPassword.image(for: .normal) == UIImage(named: "closeEye"){
            btnCurrentPassword.setImage(UIImage(named: "openEye"), for: .normal)
            textCurrentPassword.isSecureTextEntry = false
        }
        else {
            btnCurrentPassword.setImage(UIImage(named: "closeEye"), for: .normal)
            textCurrentPassword.isSecureTextEntry = true
        }
    }
    
    @IBAction func btnEnterPasswordAction(_ sender: Any) {
        if btnNewPassword.image(for: .normal) == UIImage(named: "closeEye"){
        btnNewPassword.setImage(UIImage(named: "openEye"), for: .normal)
        textNewPassword.isSecureTextEntry = false
    }
    else {
        btnNewPassword.setImage(UIImage(named: "closeEye"), for: .normal)
        textNewPassword.isSecureTextEntry = true
    }
    }
    @IBAction func btnReEnterPasswordAction(_ sender: Any) {
        if btnReEnterNewPassword.image(for: .normal) == UIImage(named: "closeEye"){
        btnReEnterNewPassword.setImage(UIImage(named: "openEye"), for: .normal)
        textReEnterNewPassword.isSecureTextEntry = false
    }
    else {
        btnReEnterNewPassword.setImage(UIImage(named: "closeEye"), for: .normal)
        textReEnterNewPassword.isSecureTextEntry = true
    }
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        
        // 1. Current Password - Only check if it's empty.
        // Do NOT check length or regex here; let the server verify the actual password.
        guard let currentPassword = textCurrentPassword.text?.trimmingCharacters(in: .whitespaces), !currentPassword.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.currentPassword)
            return
        }
        
        // 2. New Password Validation (Keep these as they are for security rules)
        guard let newPassword = textNewPassword.text?.trimmingCharacters(in: .whitespaces), !newPassword.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.newPassword)
            return
        }
        
        guard newPassword.count >= 6 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validpassword)
            return
        }
        
        guard newPassword.count <= 20 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validCountpassword)
            return
        }
        
        guard isValidPassword(newPassword) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validProperpassword)
            return
        }
        
        // 3. Confirm New Password Validation
        guard let confirmPassword = textReEnterNewPassword.text?.trimmingCharacters(in: .whitespaces), !confirmPassword.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.confirmNewPassword)
            return
        }
        
        guard confirmPassword == newPassword else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.reMatchPassword)
            return
        }
        
        // Check that they aren't changing it to the same password
        guard currentPassword != newPassword else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.oldMatchPassword)
            return
        }
        
        // 4. API Call
        // If the currentPassword is "random characters," the API will return
        // the "Incorrect Current Password" error which your VM/Protocol should handle.
        self.changePasswordVM?.changePasswordApi(
            oldPasswrd: currentPassword,
            newPaswrd: newPassword,
            confirmPaswrd: confirmPassword
        )
    }
}

//MARK: - Extension for setting of keyboard

 extension ChangePasswordVC: UITextFieldDelegate {
  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
      if let nextField = self.view.viewWithTag(textField.tag + 1) as? UITextField {
          nextField.becomeFirstResponder()
      } else {
          textField.resignFirstResponder()
      }
      return false
  }
  
  func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
      if string.contains(" ") {
          return false
      }
      return true
  }
}

//MARK: - Extension for Api Protocol----------------------------------

extension ChangePasswordVC:ChangePasswordProtocol{
    func changePasswordSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

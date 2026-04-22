//
//  ForgotPasswordVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 13/01/25.
//

import UIKit

class ForgotPasswordVC: UIViewController {
    
    //MARK: - IB Outlets -------------
    
    @IBOutlet weak var textEmail: UITextField!
    @IBOutlet weak var btnSubmit: UIButton!
    var forgotVM:ForgotVM?

    //MARK: - LifeCycle Methods -------------
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.forgotVM = ForgotVM(observer: self)

        self.navigationController?.navigationBar.isHidden = true
        textEmail.delegate = self
    }

    //MARK: - Button Actions -------------
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSubmitAction(_ sender: Any) {
        if (textEmail.text?.isEmpty)!{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.emailAddress)
        }else if isValidEmail(testStr: (textEmail.text)!) == false{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validEmailAddress)
        }else{
            self.forgotVM?.forgotApi(email: self.textEmail.text ?? "")
        }
//        let vc = LoginVC()
//        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK: - Extension for setting of keyboard -------------
extension ForgotPasswordVC: UITextFieldDelegate {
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

extension ForgotPasswordVC: ForgotProtoCol{
    func forgotSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }

}

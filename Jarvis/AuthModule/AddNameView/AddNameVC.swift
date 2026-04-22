//
//  AddNameVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class AddNameVC: UIViewController {
    
    
    
    @IBOutlet weak var termsLbl: UILabel!
    @IBOutlet weak var textFirstaName: UITextField!
    @IBOutlet weak var textLastName: UITextField!
    var addNameVM:AddNameVM?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setTermsAndConditionsText()
        self.addNameVM = AddNameVM(observer: self)
        
    }
    
    func setTermsAndConditionsText() {
        let fullText = "By tapping “Agree & Continue,” you agree to the Jarvis Terms of use and all the terms found here."
        let redText1 = "Jarvis Terms of use"
        let redText2 = "all the terms found here."
        
        let attributedString = NSMutableAttributedString(string: fullText)
        
        // Apply white color to the entire text
        attributedString.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 0, length: fullText.count))
        
        // Apply red color to "Jarvis Terms of use"
        if let range1 = fullText.range(of: redText1) {
            let nsRange1 = NSRange(range1, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: UIColor.red, range: nsRange1)
        }
        
        // Apply red color to "all the terms found here."
        if let range2 = fullText.range(of: redText2) {
            let nsRange2 = NSRange(range2, in: fullText)
            attributedString.addAttribute(.foregroundColor, value: UIColor.red, range: nsRange2)
        }
        
        self.termsLbl.attributedText = attributedString
        self.termsLbl.numberOfLines = 0
    }
    
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnSubmitAction(_ sender: UIButton) {
        if (self.textFirstaName.text?.isEmpty)!{
            NotificationAlert.notificationAlert(titles:ConstantStringMsg.firstName)
        }else if (self.textFirstaName.text?.trimmingCharacters(in: .whitespaces).isEmpty)!{
            NotificationAlert.notificationAlert(titles:ConstantStringMsg.firstName)
        }else if !self.isValidName(self.textFirstaName.text ?? ""){
            NotificationAlert.notificationAlert(titles:ConstantStringMsg.firstNameValid)
        }else if self.textFirstaName.text?.count ?? 0 > 25{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstNameCount)
        }else{
            sender.isUserInteractionEnabled = false
            self.addNameVM?.addNameApi(fName: self.textFirstaName.text ?? "" , lName: self.textLastName.text ?? "")
            DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
                sender.isUserInteractionEnabled = true
            })
        }
    }
}

extension AddNameVC:AddNameProtcol{
    func addNameSuccess() {
        let name = "\(self.addNameVM?.addNameData?.firstName ?? "") \(self.addNameVM?.addNameData?.lastName ?? "")"
        
        print(name,"NAme")
        let vc = PlayNameVC()//NamePronounciationVC()
        vc.updateName = name
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

//
//  SignUpVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 13/01/25.
//

import UIKit
import CountryPicker
import CountryPickerView
import SwiftUI





class SignUpVC: UIViewController {
    
    //MARK: - IB Outlets
    @IBOutlet weak var textName: UITextField!
    @IBOutlet weak var textLastName: UITextField!
    @IBOutlet weak var textEmail: UITextField!
    @IBOutlet weak var textPhoneNo: UITextField!
    @IBOutlet weak var textPassword: UITextField!
    @IBOutlet weak var textConfirmPassword: UITextField!
    @IBOutlet weak var btnPasswordEye: UIButton!
    @IBOutlet weak var btnConfirmPasswordEye: UIButton!
    @IBOutlet weak var btnCheck: UIButton!
    @IBOutlet weak var btnSignUp: UIButton!
    @IBOutlet weak var btnCountry: UIButton!
    @IBOutlet weak var lblCountryCode: UILabel!
    @IBOutlet weak var imgCountry: UIImageView!
    
    @IBOutlet weak var lblTerms: UILabel!
    var signupVM:SignUpVM?
    var selectedCountry: CountryPicker.Country?
    
    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.signupVM = SignUpVM(observer: self)
        self.setTextFieldDelegate()
        self.navigationController?.navigationBar.isHidden = true
    }
    //MARK: - Functions
    func setTextFieldDelegate(){
        self.textPassword.isSecureTextEntry = true
        self.textConfirmPassword.isSecureTextEntry = true
        self.textName.delegate = self
        self.textLastName.delegate = self
        self.textEmail.delegate = self
        self.textPhoneNo.delegate = self
        self.textPassword.delegate = self
        self.textConfirmPassword.delegate = self
        self.textName.tag = 1
        self.textLastName.tag = 2
        self.textEmail.tag = 3
        self.textPhoneNo.tag = 4
        self.textPassword.tag = 5
        self.textConfirmPassword.tag = 6
        self.initializeHideKeyboard()
        self.setupTermsLabel()
    }
    
    
    
    func updateTitle(){
        let fullText = "I have read and agree to Terms & Conditions"
        let termsText = "Terms & Conditions"

        // Define fonts
        let regularFont = UIFont.systemFont(ofSize: 14)
        let boldFont = UIFont.boldSystemFont(ofSize: 16) // slightly larger

        // Create attributed string
        let attributedString = NSMutableAttributedString(string: fullText, attributes: [
            .foregroundColor: UIColor.white,
            .font: regularFont
        ])

        // Find range of "Terms & Conditions"
        if let termsRange = fullText.range(of: termsText) {
            let nsRange = NSRange(termsRange, in: fullText)
            attributedString.addAttributes([
                .font: boldFont,
                .foregroundColor: UIColor.white
            ], range: nsRange)
        }

       
        self.lblTerms.attributedText = attributedString

    }
    
    
    func setupTermsLabel() {
        let fullText = "I have read and agree to Terms & Conditions"
        let termsText = "Terms & Conditions"
        
        let regularFont = UIFont.systemFont(ofSize: 14)
        let boldFont = UIFont.boldSystemFont(ofSize: 15)
        
        let attributedString = NSMutableAttributedString(string: fullText, attributes: [
            .font: regularFont,
            .foregroundColor: UIColor.white
        ])
        
        if let range = fullText.range(of: termsText) {
            let nsRange = NSRange(range, in: fullText)
            attributedString.addAttributes([
                .font: boldFont,
                .foregroundColor: UIColor.white,
                .underlineStyle: NSUnderlineStyle.single.rawValue
            ], range: nsRange)
        }
        
        self.lblTerms.attributedText = attributedString
        self.lblTerms.isUserInteractionEnabled = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.handleTapOnLabel(_:)))
        self.lblTerms.addGestureRecognizer(tapGesture)
    }

        @objc func handleTapOnLabel(_ gesture: UITapGestureRecognizer) {
            let termsText = "Terms & Conditions"
            guard let text = lblTerms.attributedText?.string else { return }
            let nsText = text as NSString
            let range = nsText.range(of: termsText)

            let tapLocation = gesture.location(in: self.lblTerms)

            // Create layout manager to calculate tap location in text
            let textStorage = NSTextStorage(attributedString: self.lblTerms.attributedText!)
            let layoutManager = NSLayoutManager()
            let textContainer = NSTextContainer(size: self.lblTerms.bounds.size)
            textContainer.lineFragmentPadding = 0
            textContainer.maximumNumberOfLines = self.lblTerms.numberOfLines
            textContainer.lineBreakMode = self.lblTerms.lineBreakMode

            layoutManager.addTextContainer(textContainer)
            textStorage.addLayoutManager(layoutManager)

            let characterIndex = layoutManager.characterIndex(for: tapLocation, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)

            if NSLocationInRange(characterIndex, range) {
                if let url = URL(string: "https://example.com/terms") {
                    UIApplication.shared.open(url)
                }
            }
        }
    
    //MARK: - Button Actions
    @IBAction func btnCheckAction(_ sender: UIButton) {
        sender.isSelected.toggle()

    }
    
    @IBAction func btnPasswordEyeAction(_ sender: Any) {
        if self.btnPasswordEye.image(for: .normal) == UIImage(named: "openEye"){
            self.btnPasswordEye.setImage(UIImage(named: "closeEye"), for: .normal)
            self.textPassword.isSecureTextEntry = true
        }
        else{
            self.btnPasswordEye.setImage(UIImage(named: "openEye"), for: .normal)
            self.textPassword.isSecureTextEntry = false
        }
    }
    
    
    @IBAction func btnConfirmPasswordEyeAction(_ sender: Any) {
        if self.btnConfirmPasswordEye.image(for: .normal) == UIImage(named: "openEye"){
            self.btnConfirmPasswordEye.setImage(UIImage(named: "closeEye"), for: .normal)
            self.textConfirmPassword.isSecureTextEntry = true
        }
        else{
            self.btnConfirmPasswordEye.setImage(UIImage(named: "openEye"), for: .normal)
            self.textConfirmPassword.isSecureTextEntry = false
        }
    }
    
  

    
    @IBAction func btnSignUpAction(_ sender: Any) {
        guard let firstName = self.textName.text?.trimmingCharacters(in: .whitespaces), !firstName.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstName)
            return
        }
        
        guard self.isValidName( firstName) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstNameValid)
            return
        }
        guard firstName.count <= 25 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstNameCount)
            return
        }
        
        guard let lastName = self.textLastName.text?.trimmingCharacters(in: .whitespaces), !lastName.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastName)
            return
        }
        
        guard self.isValidName( lastName) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastNameValid)
            return
        }
        guard lastName.count <= 25 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastNameCount)
            return
        }
        
        guard let email = self.textEmail.text?.trimmingCharacters(in: .whitespaces), !email.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.emailAddress)
            return
        }
        
        guard self.isValidEmail(testStr: email) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validEmailAddress)
            return
        }
        if let phone = textPhoneNo.text, !phone.isEmpty {
          let count = phone.count
            if count < 10 || count > 12 {
                NotificationAlert.notificationAlert(
                    titles: ConstantStringMsg.phoneValid
                )
                return
            }
        }

        
        guard let password = self.textPassword.text, !password.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.password)
            return
        }
        
        guard password.count >= 6 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validpassword)
            return
        }
        
        guard password.count <= 20 else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validCountpassword)
            return
        }
        
        guard self.isValidPassword(password) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validProperpassword)
            return
        }
        
        guard let confirmPassword = self.textConfirmPassword.text, !confirmPassword.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.confirmNewPassword)
            return
        }

        guard password == confirmPassword else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.reMatchPassword)
            return
        }
        
        guard self.btnCheck.isSelected else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.termCondition)
            return
        }
        
        // Proceed with signup API
        self.signupVM?.signUpApi(firstName: firstName, lastName: lastName, email: email, password: password, confirmPassword: confirmPassword, phoneNumber: "", countryCode: "")
    }
    
   


    @IBAction func btnLoginAction(_ sender: Any) {
        let vc = LoginVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnCountryCodeAction(_ sender: Any) {
        let pickerView = CountryPickerWithSections(
            selectedCountry: Binding(
                get: { self.selectedCountry },
                set: { country in
                    self.selectedCountry = country
                    self.lblCountryCode.text = country?.dialingCode
                    self.imgCountry.image = country?.flag
                }
            )
        )

        let hostingVC = UIHostingController(rootView: pickerView)
        present(hostingVC, animated: true)
//        let countryController =                           .presentController(on: self) { (country: Country) in
//            self.lblCountryCode.text = country.dialingCode
//            self.imgCountry.image = country.flag
//        }
    }
}
//MARK: - Extension for setting of keyboard -------------
extension SignUpVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if let nextField = self.view.viewWithTag(textField.tag + 1) as? UITextField {
            nextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return false
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // 1. Calculate the new proposed text
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        // 2. Prevent spaces in specific fields
        if textField == textEmail || textField == textPassword || textField == textPhoneNo || textField == textConfirmPassword {
            if string.contains(" ") { return false }
        }
        
        // 3. Apply Character Count Restrictions and Type Validation
        switch textField {
            
        case textName, textLastName:
            // Restrict Names to 25 characters
            if updatedText.count > 25 { return false }
            
            // Allow only letters and spaces
            if !string.isEmpty {
                let allowedCharacters = CharacterSet.letters.union(.whitespaces)
                let characterSet = CharacterSet(charactersIn: string)
                if !allowedCharacters.isSuperset(of: characterSet) { return false }
            }
            return true
            
        case textPhoneNo:
            // Restrict Phone to 12 characters and only numbers
            if updatedText.count > 12 { return false }
            if !string.isEmpty {
                let isNumber = CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string))
                if !isNumber { return false }
            }
            return true
            
        case textPassword, textConfirmPassword:
            // Restrict Password to 20 characters
            return updatedText.count <= 20
            
        case textEmail:
            // Optional: limit email length to something reasonable like 50
            return updatedText.count <= 50
            
        default:
            return true
        }
    }
}

extension SignUpVC:SignUpProtocol{
    func signUpSuccess() {
        
        self.navigationController?.popViewController(animated: true)
    }
    
    
}

extension UIViewController{
    func isValidName(firstName: String) -> Bool {
        let nameRegex = "^[A-Za-z]+( [A-Za-z]+)*$"
        let namePredicate = NSPredicate(format: "SELF MATCHES %@", nameRegex)
        return namePredicate.evaluate(with: firstName)
    }
}

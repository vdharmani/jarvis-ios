//
//  LoginVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 08/01/25.
//

import UIKit
import AuthenticationServices
import GoogleSignIn

class LoginVC: UIViewController,ASAuthorizationControllerDelegate {
    
    //MARK: - IB Outlets -------------
    @IBOutlet weak var textEmail: UITextField!
    @IBOutlet weak var textPassword: UITextField!
    @IBOutlet weak var btnCheck: UIButton!
    @IBOutlet weak var btnLogin: UIButton!
    @IBOutlet weak var btnEye: UIButton!
    var loginVM:LoginVM?
    var rememberMeSelected = false
  
    //MARK: - LifeCycle Methods -------------
    override func viewDidLoad() {
        super.viewDidLoad()
        DataManager.getUserData = nil
        DataManager.saveDailyGoals = false
        self.setTextFieldDelegate()
        self.textPassword.isSecureTextEntry = true
        self.navigationController?.navigationBar.isHidden = true
        self.loginVM = LoginVM(observer: self)
        self.btnCheck.isSelected = self.rememberMeSelected
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.textEmail.text =  UserDefaults.standard.value(forKey: "USER_EMAIL") as? String
        self.textPassword.text =  UserDefaults.standard.value(forKey: "USER_PASSWORD") as? String
        self.textPassword.isSecureTextEntry = true
        self.btnCheck.isSelected = textEmail.text?.count ?? 0 > 0
    }
    
    func setTextFieldDelegate(){
        self.textEmail.delegate = self
        self.textPassword.delegate = self
        self.textEmail.tag = 1
        self.textPassword.tag = 2
        self.initializeHideKeyboard()
    }
    
    //MARK: - Button Actions -------------
    @IBAction func btnEyeAction(_ sender: Any) {
        if self.btnEye.image(for: .normal) == UIImage(named: "openEye"){
            self.btnEye.setImage(UIImage(named: "closeEye"), for: .normal)
            self.textPassword.isSecureTextEntry = true
        }
        else{
            self.btnEye.setImage(UIImage(named: "openEye"), for: .normal)
            self.textPassword.isSecureTextEntry = false
        }
    }
    
    @IBAction func btnCheckAction(_ sender: UIButton) {
        sender.isSelected.toggle()
    }
    
    @IBAction func btnForgotPassowordAction(_ sender: Any) {
        let vc = ForgotPasswordVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnLoginAction(_ sender: Any) {
        guard let email = self.textEmail.text?.trimmingCharacters(in: .whitespaces), !email.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.emailAddress)
            return
        }
        
        guard isValidEmail(testStr: email) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validEmailAddress)
            return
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
        
        guard isValidPassword(password) else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.validProperpassword)
            return
        }
        
        self.loginVM?.loginApi(email: email, password: password)
        self.btnLogin.isUserInteractionEnabled = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.btnLogin.isUserInteractionEnabled = true
        }
    }
    
    @IBAction func btnGoogleLoginAction(_ sender: Any) {
        self.handleGoogleSignInButton()
    }
    
    func handleGoogleSignInButton() {
        let id = "680432190994-oh5e6e77p6vljghip09j7jc17mhfecdf.apps.googleusercontent.com"
        let config = GIDConfiguration(clientID: id)
        
        GIDSignIn.sharedInstance.configuration = config
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { user, error in
            guard let signInUser = user else {  return }
            let dict = ["first_name":signInUser.user.profile?.givenName ?? "","last_name":signInUser.user.profile?.familyName ?? "","profile_image":signInUser.user.profile?.imageURL(withDimension: 0)?.description ?? "","email":signInUser.user.profile?.email ?? "","google_id":signInUser.user.userID ?? "","device_type":"2","device_token":DataManager.deviceToken ?? "","login_type":1]
            self.loginVM?.googleLoginApi(dict: dict as [String : Any])
        }
    }
    
    
    @IBAction func btnAppleLoginAction(_ sender: Any) {
        self.signInWithApple()
    }
    
    func signInWithApple() {
        print("sign in with apple clicked")
        let appleIdProvider = ASAuthorizationAppleIDProvider()
        let request = appleIdProvider.createRequest()
        request.requestedScopes = [.email,.fullName]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    @IBAction func btnSignUpAction(_ sender: Any) {
        let vc = SignUpVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

//MARK: - Extension for setting of keyboard -------------
extension LoginVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if let nextField = self.view.viewWithTag(textField.tag + 1) as? UITextField {
            nextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return false
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == textEmail || textField == textPassword {
            if string.contains(" ") {
                return false
            }
        }
        return true
        
    }
}

extension LoginVC :LoginProtocol{
    func appleLoginSuccess() {
        DataManager.token = self.loginVM?.token ?? ""
        DataManager.userID = self.loginVM?.loginData?.id ?? 0
        DataManager.getUserData = self.loginVM?.loginData
        if self.loginVM?.appleLogin?.onboardingStep == 2{
            self.sceneDelegate?.setRoot()
        }
        else{
            self.navigationController?.pushViewController(OnboardingVC(), animated: true)
        }
    }
    
    func loginSuccess() {
        DataManager.token = self.loginVM?.token ?? ""
        DataManager.userID = self.loginVM?.loginData?.id ?? 0
        DataManager.getUserData = self.loginVM?.loginData
        if self.btnCheck.isSelected == true {
            let text = self.textEmail.text ?? ""
            let pass = self.textPassword.text ?? ""
            UserDefaults.standard.set(text, forKey:"USER_EMAIL")
            UserDefaults.standard.set(pass, forKey:"USER_PASSWORD")
            print("\(text) \(pass)")
        } else {
            UserDefaults.standard.removeObject(forKey: "USER_EMAIL")
            UserDefaults.standard.removeObject(forKey: "USER_PASSWORD")
        }
        if self.loginVM?.loginData?.onboardingStep == 2{
            self.sceneDelegate?.setRoot()
        }
        else{
            self.navigationController?.pushViewController(OnboardingVC(), animated: true)
        }
        
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
        
    }
}

extension LoginVC : ASAuthorizationControllerPresentationContextProviding{
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return view.window!
    }
    
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("\(error.localizedDescription)")
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        switch authorization.credential {
        case let credentials as ASAuthorizationAppleIDCredential:
            let userIdentifier = credentials.user
            let fullName = credentials.fullName
            let email = credentials.email ??  KeychainHelper.shared.get(forKey: "appleEmail") ?? ""
            let firstName = fullName?.givenName ?? KeychainHelper.shared.get(forKey: "firstName") ?? ""
            let lastName = fullName?.familyName ?? KeychainHelper.shared.get(forKey: "lastName") ?? ""
            
            let fullNameString = [fullName?.givenName, fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")
            print("User Identifier: \(userIdentifier)")
            print("Full Name: \(fullNameString)")
            print("Email: \(email)")
            KeychainHelper.shared.save(userIdentifier, forKey: "appleUserID")
            KeychainHelper.shared.save(fullNameString, forKey: "appleFullName")
            KeychainHelper.shared.save(firstName, forKey: "firstName")
            KeychainHelper.shared.save(lastName, forKey: "lastName")
            KeychainHelper.shared.save(email, forKey: "appleEmail")
            let storedEmail = KeychainHelper.shared.get(forKey: "appleEmail") ?? ""
            let appleId = KeychainHelper.shared.get(forKey: "appleUserID") ?? ""
            let fName = KeychainHelper.shared.get(forKey: "firstName") ?? ""
            let lName = KeychainHelper.shared.get(forKey: "lastName") ?? ""
            self.loginVM?.appleLoginApi(appleID: appleId, firstName: fName, lastName: lName, profileImage: Data(), email: storedEmail)
        case let credentials as ASPasswordCredential:
            print("Password: \(credentials.password)")
            
        default:
            let alert = UIAlertController(title: ConstantStringMsg.appleTitle,
                                          message: ConstantStringMsg.wrongMessage,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: ConstantStringMsg.OkTitle, style: .cancel, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    }
}

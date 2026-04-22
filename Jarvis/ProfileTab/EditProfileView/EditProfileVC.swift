//
//  EditProfileVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit
import SDWebImage

class EditProfileVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    //MARK: - IB Outlets--------------------------------
    @IBOutlet weak var textFirstName: UITextField!
    @IBOutlet weak var userprofile: UIImageView!
    @IBOutlet weak var textLastName: UITextField!
    var editProfile = LoginData()
    var editProfileVm:EditProfileVM?
    //MARK: - LifeCyle Methods--------------------------------
    override func viewDidLoad() {

        super.viewDidLoad()
        textsetTextfieldDelegate()
        setupImageViewTapGesture()
        setUP()
        self.editProfileVm = EditProfileVM(observer: self)
    }
    
    func setUP(){
        self.textFirstName.text = self.editProfile.firstName ?? ""
        self.textLastName.text = self.editProfile.lastName ?? ""
        self.userprofile.sd_setImage(with: URL(string: self.editProfile.profileImage ?? ""),placeholderImage: UIImage(named: "profile"))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = true
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.tabBarController?.tabBar.isHidden = false
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.additionalSafeAreaInsets.bottom = 0
    }
    
    //MARK: - Button Actions --------------------------------
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        if (textFirstName.text?.isEmpty)!{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstName)
        }else if (textFirstName.text?.trimmingCharacters(in: .whitespaces).isEmpty)!{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstName)
        }else if !isValidName(textFirstName.text!){
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstNameValid)
        }else if textFirstName.text?.count ?? 0 > 25 {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.firstNameCount)
        }
        else if (textLastName.text?.isEmpty)!{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastName)
        }else if (textLastName.text?.trimmingCharacters(in: .whitespaces).isEmpty)!{
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastName)
        }else if !isValidName(textLastName.text!){
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastNameValid)
        }
        else if textLastName.text?.count ?? 0 > 25 {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.lastNameCount)
        } else if userprofile.image == nil || userprofile.image == UIImage(named: "profile") {
            NotificationAlert.notificationAlert(titles: "Please select a profile picture.")
        }
        else{
            self.editProfileVm?.editProfileApi(fName: self.textFirstName.text ?? "", lName: self.textLastName.text ?? "", ImgProfile: self.userprofile.image?.pngData() ?? Data())
        }
        
    }
    
    @IBAction func btnSetProfileAction(_ sender: Any) {
        showImagePickerOptions()
        
    }
    
    // MARK: - Private Methods--------------------------------
    func textsetTextfieldDelegate(){
        textFirstName.delegate = self
        textLastName.delegate = self
        textFirstName.tag = 1
        textLastName.tag = 2
    }
    
    private func setupImageViewTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(showImagePickerOptions))
        userprofile.isUserInteractionEnabled = true
        userprofile.addGestureRecognizer(tapGesture)
    }
    
    @objc private func showImagePickerOptions() {
        let alert = UIAlertController(title: "Select Image", message: "Choose an option to select your image", preferredStyle: .actionSheet)
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
               alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { _ in
                   self.openCamera()
               }))
           }
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default, handler: { _ in
            self.openPhotoLibrary()
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    private func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = .camera
            picker.allowsEditing = true
            present(picker, animated: true, completion: nil)
        } else {
            NotificationAlert.notificationAlert(titles: "Camera is not available on this device")
        }
    }
    private func openPhotoLibrary() {
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = .photoLibrary
            picker.allowsEditing = true
            present(picker, animated: true, completion: nil)
        }
    }
    
    // MARK: - UIImagePickerControllerDelegate--------------------------------
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            userprofile.image = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            userprofile.image = originalImage
        }
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

//MARK: - Extension for setting of keyboard--------------------------------
extension EditProfileVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if let nextField = self.view.viewWithTag(textField.tag + 1) as? UITextField {
            nextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return false
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == textLastName{
            if string.contains(" ") {
                return false
            }
        }
        return true
    }
}

//MARK: - Extension for ApiProtocol--------------------------------

extension EditProfileVC:EditProfileProtocol{
    func editSuccess() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3, execute: {
        self.navigationController?.popViewController(animated: true)
        })
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

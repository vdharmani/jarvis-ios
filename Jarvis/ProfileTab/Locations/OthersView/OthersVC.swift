//
//  OthersVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit

class OthersVC: UIViewController {

    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var textView: UITextView!
    var locationVm:LocationVM?
    var onSaveFitness: ((String) -> Void)?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.locationVm = LocationVM(observer: self)
        let tapGest = UITapGestureRecognizer(target: self, action: #selector(backDismiss))
        self.topView.addGestureRecognizer(tapGest)    }
    
    @objc func backDismiss(){
        self.dismiss(animated: true, completion: nil)
    }

    @IBAction func btnSubmitAction(_ sender: Any) {
       if (textView.text.trimmingCharacters(in: .whitespaces).isEmpty){
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.loactions)
        }else{
            self.locationVm?.addOtherLocationType(name: self.textView.text ?? "")
        }
//        self.dismiss(animated: true)
    }
}



extension OthersVC:LocationProtocol{
    func deleteAddressSucess() {
        ""
    }
    
    func makeAddressDefaultSuccess() {
        ""
    }
    
    func addOtherLocationSuccess() {
        self.onSaveFitness?("")
        self.dismiss(animated: true, completion: nil)
    }
    
    func getLocationTypeSuccess() {
        ""
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func addUserLocationSpecificTypeSuccess() {
        ""
    }
}

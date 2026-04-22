//
//  VoiceIDVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 13/01/25.
//

import UIKit

class VoiceIDVC: UIViewController {
    var voiceIdVM:VoiceIDVM?
    @IBOutlet weak var backBtn: UIButton!
    var comeFromProfile = Bool()
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        self.voiceIdVM = VoiceIDVM(observer: self)
        if comeFromProfile ==  true{
            self.backBtn.isHidden = false
        }else{
            self.backBtn.isHidden = true
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnRemindAction(_ sender: UIButton) {
        if comeFromProfile {
            self.navigationController?.popViewController(animated: true)
        }else{
            sender.isUserInteractionEnabled = false
            self.voiceIdVM?.onbOardingStepApi(isRemindLater: "1")
            DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
                sender.isUserInteractionEnabled = true
                
            })
        }
        //        let vc = AllowNotificationVC()
        //        self.navigationController?.pushViewController(vc, animated: true)
        //
    }
    
    @IBAction func btnAgreeAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.voiceIdVM?.onbOardingStepApi(isRemindLater: "0")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
        
        //        let vc = YourNameVC()
        //        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension VoiceIDVC:VoiceIdProtocol{
    func OnBaordingSuccess(remindLater: String) {
        if remindLater == "1"{
            let vc =  TabBarVC ()//AllowNotificationVC()
            self.navigationController?.pushViewController(vc, animated: true)
        }else if remindLater == "0"{
            let vc = YourNameVC()
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
        
    }
    
    
}

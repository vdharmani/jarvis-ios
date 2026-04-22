//
//  SetUpFeature.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class SetUpFeature: UIViewController {
    var setUpFeatureVm:SetUpFeatureVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpFeatureVm = SetUpFeatureVM(observer: self)
    }
    
    @IBAction func btnSetUpFeatureAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.setUpFeatureVm?.onBoardingPronounciationStepApi(step: "6")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
}


extension SetUpFeature:SetUpFeatureProtocol{
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func OnboardigSuccess() {
        let vc =  AddFamilyProfileVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    }
    
    


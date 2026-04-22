//
//  HealthKitPermissionVC.swift
//  Jarvis
//
//  Created by dharmani on 29/01/26.
//

import UIKit

class HealthKitPermissionVC: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
    }
    
    @IBAction func dontAllowBtnAction(_ sender: Any) {
        self.sceneDelegate?.setRoot()
    }
    
    @IBAction func allowBtnAction(_ sender: Any) {
        HealthKitManager.shared.requestAuthorization { status in
            self.sceneDelegate?.setRoot()
        }
    }
}

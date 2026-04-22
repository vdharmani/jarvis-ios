//
//  PrivacyPolicyVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class PrivacyPolicyVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

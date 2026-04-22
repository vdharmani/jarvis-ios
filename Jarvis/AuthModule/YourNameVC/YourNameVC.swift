//
//  YourNameVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class YourNameVC: UIViewController {

    @IBOutlet weak var accountHolderNameLbl: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func btnNameAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        let vc = NamePronounciationVC()
        vc.updateName = self.accountHolderNameLbl.text ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
    @IBAction func buttonAddNameAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        let vc = AddNameVC()
        self.navigationController?.pushViewController(vc, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

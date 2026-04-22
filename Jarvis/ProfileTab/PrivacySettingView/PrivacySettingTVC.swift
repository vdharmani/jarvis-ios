//
//  PrivacySettingTVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class PrivacySettingTVC: UITableViewCell {

    
    @IBOutlet weak var lblPrivacySettings: UILabel!
    @IBOutlet weak var switchbutton: UISwitch!
    var switchChanged: ((Bool) -> Void)?

    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        
        switchbutton.addTarget(self, action: #selector(switchSettingsAction(_:)), for: .valueChanged)
        updateSwitchAppearance()
    }
    func updateSwitchAppearance() {
        if switchbutton.isOn {
            switchbutton.onTintColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1) // Red when ON
            switchbutton.backgroundColor = .clear
        } else {
            switchbutton.onTintColor = .clear
            switchbutton.backgroundColor = #colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1) // Gray when OFF
        }
        
        switchbutton.layer.cornerRadius = switchbutton.frame.height / 2
        switchbutton.clipsToBounds = true
    }


    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

       
    }
    
    @IBAction func switchSettingsAction(_ sender: UISwitch) {
        updateSwitchAppearance()
        switchChanged?(sender.isOn)

    }
}

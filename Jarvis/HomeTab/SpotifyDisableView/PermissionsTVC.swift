//
//  PermissionsTVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/01/25.
//

import UIKit

class PermissionsTVC: UITableViewCell {

    @IBOutlet weak var switchBtn: UISwitch!
    @IBOutlet weak var lblSettings: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        switchBtn.addTarget(self, action: #selector(btnnSwitchh(_:)), for: .valueChanged)
        updateSwitchAppearance()
    }
    func updateSwitchAppearance() {
        if switchBtn.isOn {
            switchBtn.onTintColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1) // Red when ON
            switchBtn.backgroundColor = .clear
        } else {
            switchBtn.onTintColor = .clear
            switchBtn.backgroundColor = #colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1) // Gray when OFF
        }
        
        switchBtn.layer.cornerRadius = switchBtn.frame.height / 2
        switchBtn.clipsToBounds = true
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @IBAction func btnnSwitchh(_ sender: Any) {
        updateSwitchAppearance()

    }
    
}

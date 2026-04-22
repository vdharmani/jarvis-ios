//
//  OptionsTVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class OptionsTVC: UITableViewCell {

    @IBOutlet weak var selectedCircle: UIImageView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var nameLBl: UILabel!
    @IBOutlet weak var playBtn: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        
    }
    
}

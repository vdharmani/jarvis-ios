//
//  EventTVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class EventTVC: UITableViewCell {

    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var lblLocation: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    
    @IBOutlet weak var startEndDate: UILabel!
    
    @IBOutlet weak var startEndTimeLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

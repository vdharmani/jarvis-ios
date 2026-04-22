//
//  RemainderTVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class RemainderTVC: UITableViewCell {

    @IBOutlet weak var colorView: UIView!
    @IBOutlet weak var btnMoreOptions: UIButton!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var redesignLbl: UILabel!
    @IBOutlet weak var meetingLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

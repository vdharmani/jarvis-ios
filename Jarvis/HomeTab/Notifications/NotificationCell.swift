//
//  NotificationCell.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class NotificationCell: UITableViewCell {

    @IBOutlet weak var detailLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var notifyImg: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

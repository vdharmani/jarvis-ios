//
//  DayPickerTableViewCell.swift
//  Jarvis
//
//  Created by dharmani on 05/01/26.
//

import UIKit

class DayPickerTableViewCell: UITableViewCell {
    @IBOutlet weak var dayTitleLbl: UILabel!
    @IBOutlet weak var selectedBtn: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

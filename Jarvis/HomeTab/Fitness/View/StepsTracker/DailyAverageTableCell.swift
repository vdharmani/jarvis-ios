//
//  DailyAverageTableCell.swift
//  Jarvis
//
//  Created by dr mac on 27/01/25.
//

import UIKit

class DailyAverageTableCell: UITableViewCell {

    @IBOutlet weak var hashLbl: UILabel!
    @IBOutlet weak var stepsLbl: UILabel!
    @IBOutlet weak var daysLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

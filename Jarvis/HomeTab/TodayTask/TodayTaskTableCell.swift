//
//  TodayTaskTableCell.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit

class TodayTaskTableCell: UITableViewCell {
    @IBOutlet weak var btnEdit: UIButton!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var descriptionLbl: UILabel!
    @IBOutlet weak var btnDelete: UIButton!
    @IBOutlet weak var btnMarkComplete: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
    }
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
}

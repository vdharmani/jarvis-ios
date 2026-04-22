//
//  EventsListTableCell.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class EventsListTableCell: UITableViewCell {

    @IBOutlet weak var btnMoreOptions: UIButton!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var detailLbl: UILabel!
    @IBOutlet weak var placeLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

//
//  RepeatTableCell.swift
//  Jarvis
//
//  Created by dr mac on 29/01/25.
//

import UIKit

class RepeatTableCell: UITableViewCell {

    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var tickImage: UIImageView!
    @IBOutlet weak var dashLbl: UILabel!
    @IBOutlet weak var repeatLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

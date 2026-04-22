//
//  SeeAllTableViewCell.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit

class SeeAllTableViewCell: UITableViewCell {

    @IBOutlet weak var singerLbl: UILabel!
    @IBOutlet weak var titleNameLbl: UILabel!
    @IBOutlet weak var musicImage: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}

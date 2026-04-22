//
//  LinkServiceTableViewCell.swift
//  Jarvis
//
//  Created by dr mac on 04/02/25.
//

import UIKit

class LinkServiceTableViewCell: UITableViewCell {

    @IBOutlet weak var linkImage: UIImageView!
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

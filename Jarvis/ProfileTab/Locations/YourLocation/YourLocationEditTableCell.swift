//
//  YourLocationEditTableCell.swift
//  Jarvis
//
//  Created by dr mac on 04/02/25.
//

import UIKit

class YourLocationEditTableCell: UITableViewCell {

    @IBOutlet weak var deleteBtn: UIButton!
    @IBOutlet weak var dotundotImg: UIImageView!
    @IBOutlet weak var addressLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
       
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}

//
//  WeatherCollectionViewCell.swift
//  Jarvis
//
//  Created by dr mac on 24/01/25.
//

import UIKit

class WeatherCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var tempLbl: UILabel!
    @IBOutlet weak var weatherImg: UIImageView!
    @IBOutlet weak var timeLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        tempLbl.textColor = #colorLiteral(red: 0.8569224477, green: 0.8521482348, blue: 0.8558059335, alpha: 1)
        timeLbl.textColor = #colorLiteral(red: 0.9999999404, green: 1, blue: 0.9999999404, alpha: 1)

    }

}

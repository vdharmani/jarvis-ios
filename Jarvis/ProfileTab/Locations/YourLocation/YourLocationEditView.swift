//
//  YourLocationEditView.swift
//  Jarvis
//
//  Created by dr mac on 04/02/25.
//
protocol YourLocationEditViewDelegate: AnyObject {
    func addButtonTapped(in section: Int)
}

import UIKit

class YourLocationEditView: UITableViewHeaderFooterView {

    
    @IBOutlet weak var btnAdd: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    weak var delegate: YourLocationEditViewDelegate?
        var section: Int = 0  

    override func awakeFromNib() {
        super.awakeFromNib()
        btnAdd.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
    }
    @objc func addButtonTapped() {
            delegate?.addButtonTapped(in: section)
        }
}

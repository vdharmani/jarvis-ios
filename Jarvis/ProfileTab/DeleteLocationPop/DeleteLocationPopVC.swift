//
//  DeleteLocationPopVC.swift
//  Jarvis
//
//  Created by dr mac on 11/02/25.
//

import UIKit
protocol DeleteLocPopDelegate:AnyObject {
    func updateLoc()
}
class DeleteLocationPopVC: UIViewController {

    @IBOutlet weak var yesBtn: UIButton!
    @IBOutlet weak var noBtn: UIButton!
    var tagg = Int()
    weak var delegate:DeleteLocPopDelegate?
    override func viewDidLoad() {
        super.viewDidLoad()

    }

    @IBAction func btnYesAction(_ sender: Any) {
        self.dismiss(animated: true) {
            self.delegate?.updateLoc()
        }
    }
    
    @IBAction func btnNoAction(_ sender: Any) {
        self.dismiss(animated: true)
    }
    

}

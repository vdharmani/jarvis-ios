//
//  DeleteTaskVC.swift
//  Jarvis
//
//  Created by dharmani on 09/01/26.
//

import UIKit

class DeleteEventVC: UIViewController {
    @IBOutlet weak var noBtn: UIButton!
    @IBOutlet weak var thisTaskBtn: UIButton!
    @IBOutlet weak var wholeSeriesBtn: UIButton!
    @IBOutlet weak var descriptionLbl: UILabel!
    var eventId:Int?
    var deleteEvent : ((Int)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
      
    }
    
    @IBAction func noBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            
        }
    }
    
    @IBAction func yesBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            self.deleteEvent?(self.eventId ?? 0)
        }
    }
}

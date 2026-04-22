//
//  DeleteTaskVC.swift
//  Jarvis
//
//  Created by dharmani on 09/01/26.
//

import UIKit

class DeleteReminderVC: UIViewController {
    var reminderDetails:GetReminderData?
    var deleteReminder : ((Int?,String?,Date)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
   
    }
    
    @IBAction func noBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            
        }
    }
 
    
    @IBAction func yesBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            self.deleteReminder?(self.reminderDetails?.id,self.reminderDetails?.calendar_event_id,Date(timeIntervalSince1970: Double(self.reminderDetails?.startEpochTime ?? "0") ?? 0))
        }
    }
}

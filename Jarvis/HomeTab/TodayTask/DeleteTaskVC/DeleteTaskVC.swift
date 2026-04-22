//
//  DeleteTaskVC.swift
//  Jarvis
//
//  Created by dharmani on 09/01/26.
//

import UIKit

class DeleteTaskVC: UIViewController {
    @IBOutlet weak var noBtn: UIButton!
    @IBOutlet weak var thisTaskBtn: UIButton!
    @IBOutlet weak var wholeSeriesBtn: UIButton!
    @IBOutlet weak var descriptionLbl: UILabel!
    var taskDetails:GETALLTASKData?
    var allSeries : ((Int,String,Date)->())?
    var thisTaskOnly : ((Int,String,Date)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if self.taskDetails?.repeatType == 0{
            self.descriptionLbl.text = "Are you sure you want to delete this task?"
            self.wholeSeriesBtn.isHidden = true
            self.thisTaskBtn.setTitle("Yes", for: .normal)
        }
        else{
            self.descriptionLbl.text = "Are you sure you want to delete this task or whole series?"
            self.wholeSeriesBtn.isHidden = false
            self.thisTaskBtn.setTitle("This task", for: .normal)
        }
    }
    
    @IBAction func noBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            
        }
    }
    
    @IBAction func thisTaskBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            if self.taskDetails?.repeatType == 0{
                self.allSeries?(self.taskDetails?.id ?? 0, self.taskDetails?.calendarId ?? "", Date(timeIntervalSince1970: Double(self.taskDetails?.startEpochTime ?? "0") ?? 0))
            }
            else{
                self.thisTaskOnly?(self.taskDetails?.id ?? 0, self.taskDetails?.calendarId ?? "", Date(timeIntervalSince1970: Double(self.taskDetails?.startEpochTime ?? "0") ?? 0))
            }
        }
    }
    
    @IBAction func wholeSeriesBtnAction(_ sender: Any) {
        self.dismiss(animated: false) {
            self.allSeries?(self.taskDetails?.id ?? 0, self.taskDetails?.calendarId ?? "", Date(timeIntervalSince1970: Double(self.taskDetails?.startEpochTime ?? "0") ?? 0))
        }
    }
}

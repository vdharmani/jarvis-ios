//
//  DayPickerVC.swift
//  Jarvis
//
//  Created by dharmani on 05/01/26.
//

import UIKit

class DayPickerVC: UIViewController {
    @IBOutlet weak var TblView: UITableView!
    var days = [("Sunday","Sun",7,false), ("Monday","Mon",1,false), ("Tuesday","Tues",2,false), ("Wednesday","Wed",3,false), ("Thursday","Thur",4,false), ("Friday","Fri",5,false), ("Saturday","Sat",6,false)]
    var selectDays: (([String],[String]) -> Void)?
    var selectedTaskDay = [String]()

    override func viewDidLoad() {
        super.viewDidLoad()
        for i in 0..<self.days.count {
            if self.selectedTaskDay.contains(self.days[i].2.description){
                self.days[i].3 = true
            }
        }
        self.TblView.delegate = self
        self.TblView.dataSource = self
        self.TblView.register(UINib(nibName: "DayPickerTableViewCell", bundle: nil), forCellReuseIdentifier: "DayPickerTableViewCell")
    }
    
    @IBAction func btnCancel(_ sender: Any) {
        self.dismiss(animated: false)
    }
    
    @IBAction func btnSave(_ sender: Any) {
        self.dismiss(animated: false) {
            self.selectDays?(self.days.filter({$0.3 == true}).map({$0.1}),self.days.filter({$0.3 == true}).map({$0.2.description}))
        }
    }
}

extension DayPickerVC:UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.days.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DayPickerTableViewCell", for: indexPath) as! DayPickerTableViewCell
        cell.dayTitleLbl.text = self.days[indexPath.row].0
        cell.selectedBtn.isSelected = !self.days[indexPath.row].3
        return cell
    }    
}


extension DayPickerVC:UITableViewDelegate{
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.days[indexPath.row].3.toggle()
        tableView.reloadData()
    }
}

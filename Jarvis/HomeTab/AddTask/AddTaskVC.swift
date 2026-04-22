//
//  AddTaskVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit
import EventKit

class AddTaskVC: UIViewController {
    @IBOutlet weak var btnSave: UIButton!
    @IBOutlet weak var scrollMainView: UIView!
    @IBOutlet weak var AddTaskLabel: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var repeatLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var taskText: UITextField!
    @IBOutlet weak var dateView: UIView!
    @IBOutlet weak var daysView: UIView!
    @IBOutlet weak var selectedDaysLbl: UILabel!
    @IBOutlet weak var descriptionTxtFld: UITextView!
    @IBOutlet weak var descriptionView: UIView!
    @IBOutlet weak var descriptionPlaceHolderLbl: UILabel!
    
    
    var repeatID :String = "0"
    var selectedTaskDays = [String]()
    var taskVM:AddTaskVM?
    var start_date:String?
    var start_time:String?
    var taskDetails:GETALLTASKData?
    var days = [("Sunday","Sun",7,false), ("Monday","Mon",1,false), ("Tuesday","Tues",2,false), ("Wednesday","Wed",3,false), ("Thursday","Thur",4,false), ("Friday","Fri",5,false), ("Saturday","Sat",6,false)]
    let timePicker = UIDatePicker()
    var datePicker = UIDatePicker()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tabBarController?.tabBar.isHidden = false
        self.descriptionTxtFld.delegate = self
        self.taskText.delegate = self
        
        self.taskVM = AddTaskVM(observer: self)
        if let dict = self.taskDetails{
            self.AddTaskLabel.text = "Edit Task"
            self.repeatID = "\(dict.repeatType ?? 0)"
            self.descriptionTxtFld.text = dict.description ?? ""
            self.repeatLbl.text = self.getRepeatName(from: dict.repeatType ?? 0)
            self.taskText.text = dict.title
            self.descriptionPlaceHolderLbl.isHidden = self.descriptionTxtFld.text != ""
            if dict.repeatType == 3{
                self.daysView.isHidden = false
                var selectedDays = [String]()
                self.days.forEach { day in
                    if dict.repeatDays?.contains(day.2) == true{
                        self.selectedTaskDays.append("\(day.2)")
                        selectedDays.append(day.1)
                    }
                }
                self.updateDateLabelFromAPI(from: dict.startEpochTime ?? "0")
                self.selectedDaysLbl.text = selectedDays.joined(separator: ", ")
            }
            else{
                self.updateDateLabelFromAPI(from: dict.startEpochTime ?? "0")
                self.daysView.isHidden = true
            }
        }
        else{
            self.AddTaskLabel.text = "Add Task"
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func btnDate(_ sender: Any) {
        self.view.endEditing(true)
        self.showDatePicker()
    }
    
    @IBAction func jbnBtnAction(_ sender: Any) {
        self.view.endEditing(true)
        let vc = TalkJarvisVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnSave(_ sender: Any) {
        self.view.endEditing(true)
        
        // 1. Basic Title Presence Check
        guard let title = self.taskText.text?.trimmingCharacters(in: .whitespaces), !title.isEmpty else {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.addtask)
            return
        }
        
        // 2. Title Length Validation (Max 50)
        if title.count > 50 {
            NotificationAlert.notificationAlert(titles: "Task name should not exceed 50 characters.")
            return
        }
        
        // 3. Description Length Validation (Max 200)
        let description = self.descriptionTxtFld.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if description.count > 200 {
            NotificationAlert.notificationAlert(titles: "Description should not exceed 200 characters.")
            return
        }
        
        // 4. Date and Time Presence
        guard let sDate = self.start_date, let sTime = self.start_time else {
            if self.start_date == nil {
                NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectDate)
            } else {
                NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectTime)
            }
            return
        }
        
        // 5. Past Date Validation
        // Convert current selection to a Date object to compare with "Now"
        if let selectedFullDate = self.getDateObject(dateStr: sDate, timeStr: sTime) {
            if selectedFullDate < Date() {
                NotificationAlert.notificationAlert(titles: "Cannot add a task for a past date or time.")
                return
            }
        }
        
        // 6. Weekly specific validation
        if self.repeatID == "3" && self.selectedTaskDays.isEmpty {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectDay)
            return
        }
        
        // Proceed with API Params
        var param: [String: Any] = [
            "title": title,
            "description": description,
            "start_date": sDate,
            "start_time": sTime,
            "start_epoch_time": self.convertToEpochTime(start_date: sDate, start_Time: sTime) ?? "",
            "repeat_type": self.repeatID
        ]
        
        if self.repeatID == "3" {
            param["repeat_days"] = self.selectedTaskDays.joined(separator: ",")
        }
        
        // Hit API
        if let id = self.taskDetails?.id {
            self.hitEditAndSaveAPI(dict: param, taskId: id)
        } else {
            self.hitEditAndSaveAPI(dict: param, taskId: nil)
        }
    }
    
    
    func hitEditAndSaveAPI(dict:[String:Any],taskId:Int?){
        if let id = taskId{
            self.taskVM?.editTask(dict: dict, id: id)
        }
        else{
            self.taskVM?.addTask(dict: dict)
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDays(_ sender: Any) {
        self.view.endEditing(true)
        let vc = DayPickerVC()
        vc.hidesBottomBarWhenPushed = true
        vc.modalPresentationStyle = .overFullScreen
        vc.selectDays = { days,id in
            self.selectedTaskDays = id
            self.selectedDaysLbl.text = days.joined(separator: ", ")
        }
        vc.selectedTaskDay = self.selectedTaskDays
        self.present(vc, animated: false)
    }
    
    @IBAction func btnRepeat(_ sender: Any) {
        self.view.endEditing(true)
        let vc = RepeatVC()
        vc.selectedDataCallback = { selectedData,selectedId in
            self.repeatLbl.text = selectedData
            self.repeatID = selectedId
            if selectedId == "3"{
                self.daysView.isHidden = false
            }
            else{
                self.daysView.isHidden = true
            }
        }
        vc.selectedDataId = self.repeatID
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTime(_ sender: Any) {
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.timePicker.datePickerMode = .time
        self.timePicker.preferredDatePickerStyle = .wheels
        self.timePicker.locale = Locale(identifier: "en_US_POSIX")
        self.timePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.timePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "hh:mm a"
            timeFormatter.locale = Locale(identifier: "en_US_POSIX")
            let selectedTime = timeFormatter.string(from: self.timePicker.date)
            self.timeLbl.text = selectedTime
            self.start_time = selectedTime
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    func getRepeatName(from repeatType: Int?) -> String {
        guard let type = repeatType else { return "No Repeat" }
        switch type {
        case 0: return "Does not repeat"
        case 1: return "Multiple times a day"
        case 2: return "Daily"
        case 3: return "Weekly"
        case 4: return "Monthly"
        case 5: return "Yearly"
        default: return "Custom"
        }
    }
    
    func convertToEpochTime(start_date: String, start_Time: String) -> String? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy hh:mm a" // Combine date & time format
        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // Ensures proper parsing
        
        let dateTimeString = "\(start_date) \(start_Time)"
        
        if let combinedDate = dateFormatter.date(from: dateTimeString) {
            let epochTime = Int(combinedDate.timeIntervalSince1970)
            return "\(epochTime)" // Convert to String and return
        }
        
        return nil
    }
    
    func showDatePicker(){
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.datePicker.datePickerMode = .date
        self.datePicker.preferredDatePickerStyle = .wheels
        self.datePicker.locale = Locale(identifier: "en_US_POSIX")
        self.datePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.datePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            self.updateDateLabel(date: self.datePicker.date)
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    func updateDateLabel(date: Date) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "E, d MMM"
        print(dateFormatter.string(from: date),"Dates")
        self.dateLbl.text = dateFormatter.string(from: date)
        self.dateLbl.textColor = .red
        dateFormatter.dateFormat = "dd-MM-yyyy"
        self.start_date = dateFormatter.string(from: date)
    }
    
    func updateDateLabelFromAPI(from dateString: String) {
        let date = Date(timeIntervalSince1970: Double(dateString) ?? 0)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "E, d MMM"
        self.dateLbl.text = dateFormatter.string(from: date)
        
        dateFormatter.dateFormat = "dd-MM-yyyy" // incoming format
        self.start_date = dateFormatter.string(from: date)
        
        dateFormatter.dateFormat = "hh:mm a"
        self.timeLbl.text = dateFormatter.string(from: date)
        self.start_time = dateFormatter.string(from: date)
        self.timePicker.date = date
        self.datePicker.date = date
    }
    func getDateObject(dateStr: String, timeStr: String) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy hh:mm a"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        return dateFormatter.date(from: "\(dateStr) \(timeStr)")
    }
}


extension AddTaskVC:AddTaskProtocol{
    func editTaskSuccess() {
        if self.repeatID == "3"{
            EventAndTaskManager.shared.updateWeeklyReminder(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", startDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),selectedTaskDays: self.selectedTaskDays,id: self.taskDetails?.calendarId)
        }
        else if self.repeatID == "0"{
            EventAndTaskManager.shared.updateOneDayTask(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),id: self.taskDetails?.calendarId)
        }
        else if self.repeatID == "2"{
            EventAndTaskManager.shared.updateDailyTask(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),id: self.taskDetails?.calendarId)
        }
        else if self.repeatID == "4"{
            EventAndTaskManager.shared.updateRecurringReminder(title: self.taskText.text ?? "",notes: self.descriptionTxtFld.text ?? "", recurrence: .monthly, dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),id: self.taskDetails?.calendarId)
        }
        else if self.repeatID == "5"{
            EventAndTaskManager.shared.updateRecurringReminder(title: self.taskText.text ?? "",notes: self.descriptionTxtFld.text ?? "", recurrence: .yearly, dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),id: self.taskDetails?.calendarId)
        }
        self.navigationController?.popViewController(animated: true)
    }
    
    func addTaskSuccess(dict: AddTaskData?) {
        if dict != nil{
            if self.repeatID == "3"{
                EventAndTaskManager.shared.createWeeklyReminder(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", startDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0),selectedTaskDays: self.selectedTaskDays, taskId: dict?.id)
            }
            else if self.repeatID == "0"{
                EventAndTaskManager.shared.createOneDayTask(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0), taskId: dict?.id)
            }
            else if self.repeatID == "2"{
                EventAndTaskManager.shared.createDailyTask(title: self.taskText.text ?? "", notes: self.descriptionTxtFld.text ?? "", dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0), taskId: dict?.id)
            }
            else if self.repeatID == "4"{
                EventAndTaskManager.shared.createRecurringReminder(title: self.taskText.text ?? "",notes: self.descriptionTxtFld.text ?? "", recurrence: .monthly, dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0), taskId: dict?.id)
            }
            else if self.repeatID == "5"{
                EventAndTaskManager.shared.createRecurringReminder(title: self.taskText.text ?? "",notes: self.descriptionTxtFld.text ?? "", recurrence: .yearly, dueDate: Date(timeIntervalSince1970: Double(self.convertToEpochTime(start_date: self.start_date ?? "", start_Time: self.start_time ?? "") ?? "0") ?? 0), taskId: dict?.id)
            }
            let vc = TodayTaskVC()
            self.navigationController?.navigationBar.isHidden = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func getAllTaskSuccess(filter: String) {    }
    
    func getTaskIdSuccess() {    }
    
    func updateTaskIdSuccess() {    }
    
    func deleteTaskIdSuccess() {    }
    
    func deleteTaskIdSuccess(calendarId:String,allSeriesDelete:Bool,date:Date,id:Int) {    }
    
    func completeTask(calendarId: String, date: Date, id: Int) {    }
}


extension AddTaskVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        return updatedText.count <= 50 // Limits Title to 50
    }
}

extension AddTaskVC: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        self.descriptionPlaceHolderLbl.isHidden = !textView.text.isEmpty
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
        return updatedText.count <= 200 // Limits Description to 200
    }
}

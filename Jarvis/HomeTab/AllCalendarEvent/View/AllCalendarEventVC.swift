//
//  AllCalendarEventVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit
import IQKeyboardManagerSwift
import CoreLocation


class AllCalendarEventVC: UIViewController {
    @IBOutlet weak var eventNameTxtFld: UITextField!
    @IBOutlet weak var startDateView: UIView!
    @IBOutlet weak var endDateView: UIView!
    @IBOutlet weak var startTimeView: UIView!
    @IBOutlet weak var endTimeView: UIView!
    @IBOutlet weak var addLocationView: UIView!
    @IBOutlet weak var locationView: UIView!
    @IBOutlet weak var startDateLbl: UILabel!
    @IBOutlet weak var endDateLbl: UILabel!
    @IBOutlet weak var startTimeLbl: UILabel!
    @IBOutlet weak var endTimeLbl: UILabel!
    @IBOutlet weak var locationLbl: UILabel!
    @IBOutlet weak var addressLbl: UILabel!
    @IBOutlet weak var descriptionTxtView: UITextView!
    @IBOutlet weak var descriptionView: UIView!
    @IBOutlet weak var descriptionPlaceHolderLbl: UILabel!
    @IBOutlet weak var allDaySwitch: UISwitch!
    
    let startTimePicker = UIDatePicker()
    var startDatePicker = UIDatePicker()
    let endTimePicker = UIDatePicker()
    var endDatePicker = UIDatePicker()
    
    var start_date:String?
    var start_time:String?
    var end_date:String?
    var end_time:String?
    var locationLatitude:String?
    var locationLongitude:String?
    
    var eventVM:AllCalendarEventVM?
    var eventDetails:GetAllCalendarData?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.descriptionTxtView.delegate = self
        self.eventNameTxtFld.delegate = self

        if self.eventDetails != nil{
            self.eventNameTxtFld.text  = self.eventDetails?.title
            self.startDateLbl.text  = self.eventDetails?.startEpochTime?.getEventDate
            self.startTimeLbl.text  = self.eventDetails?.startEpochTime?.getEventTime
            self.endDateLbl.text  = self.eventDetails?.endEpochTime?.getEventDate
            self.endTimeLbl.text  = self.eventDetails?.endEpochTime?.getEventTime
            let startDate = Date(timeIntervalSince1970: Double(self.eventDetails?.startEpochTime ?? "0") ?? 0)
            let endDate = Date(timeIntervalSince1970: Double(self.eventDetails?.endEpochTime ?? "0") ?? 0)
            
            let dateFormatter = DateFormatter()
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            dateFormatter.dateFormat = "dd-MM-yyyy"
            self.start_date = dateFormatter.string(from: startDate)
            self.end_date = dateFormatter.string(from: endDate)
            dateFormatter.dateFormat = "hh:mm a"
            self.start_time = dateFormatter.string(from: startDate)
            self.end_time = dateFormatter.string(from: endDate)
            self.allDaySwitch.isOn = self.eventDetails?.allDayEvent == 1
            
            if self.allDaySwitch.isOn{
                self.endTimeView.isHidden = true
                self.startTimeView.isHidden = true
                self.end_time = "11:59 PM"
                self.start_time = "12:00 AM"
            }
            else{
                self.endTimeView.isHidden = false
                self.startTimeView.isHidden = false
            }
            if (self.eventDetails?.address ?? "") == ""{
                self.locationView.isHidden = true
                self.addLocationView.isHidden = false
            }
            else{
                self.locationView.isHidden = false
                self.addLocationView.isHidden = true
            }

            self.addressLbl.text = self.eventDetails?.address
            self.locationLbl.text = self.eventDetails?.locName
            self.descriptionTxtView.text = self.eventDetails?.description
            self.descriptionPlaceHolderLbl.isHidden = !self.descriptionTxtView.text.isEmpty
            self.locationLatitude = self.eventDetails?.locLat
            self.locationLongitude = self.eventDetails?.locLng
  
        }
        else{
            
        }
        self.eventVM = AllCalendarEventVM(observer: self)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        // 1. Basic Validation Checks
        if self.eventNameTxtFld.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.event)
            return
        }
        
        if self.start_date == nil {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectstartDate)
            return
        }
        
        if self.end_date == nil {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectendDate)
            return
        }
        
        if !self.allDaySwitch.isOn {
            if self.start_time == nil {
                NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectstartTime)
                return
            }
            if self.end_time == nil {
                NotificationAlert.notificationAlert(titles: ConstantStringMsg.selectendTime)
                return
            }
        }
        
        if (self.locationLatitude ?? "") == "" || (self.locationLongitude ?? "") == "" {
            NotificationAlert.notificationAlert(titles: ConstantStringMsg.addEventLocation)
            return
        }
        
        // 2. Determine Time Strings based on All-Day status
        let sTime = self.allDaySwitch.isOn ? "12:00 AM" : (self.start_time ?? "12:00 AM")
        let eTime = self.allDaySwitch.isOn ? "11:59 PM" : (self.end_time ?? "11:59 PM")
        
        // 3. Convert to Epoch and perform Logical Validation
        guard let startEpochStr = self.convertToEpochTime(start_date: self.start_date ?? "0", start_Time: sTime),
              let endEpochStr = self.convertToEpochTime(start_date: self.end_date ?? "0", start_Time: eTime),
              let startEpoch = Int(startEpochStr),
              let endEpoch = Int(endEpochStr) else {
            NotificationAlert.notificationAlert(titles: "Invalid Date or Time format")
            return
        }
        
        // Check if End Date/Time is before or equal to Start Date/Time
        if endEpoch <= startEpoch {
            NotificationAlert.notificationAlert(titles: "End date and time must be after the start date and time.")
            return
        }
        
        // 4. Populate Dictionary and Save
        var dict = [String: Any]()
        dict["title"] = self.eventNameTxtFld.text
        dict["description"] = self.descriptionTxtView.text
        dict["all_day_event"] = self.allDaySwitch.isOn ? 1 : 0
        dict["start_epoch_time"] = startEpochStr
        dict["end_epoch_time"] = endEpochStr
        dict["location"] = self.locationLbl.text
        dict["address"] = self.addressLbl.text
        dict["latitude"] = self.locationLatitude
        dict["longitude"] = self.locationLongitude
        
        if let id = self.eventDetails?.id {
            self.eventVM?.editEvent(dict: dict, id: id)
        } else {
            self.eventVM?.allcalenderEventApi(dict: dict)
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
    
    @IBAction func btnStartDateAction(_ sender: Any) {
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.startDatePicker.datePickerMode = .date
        self.startDatePicker.preferredDatePickerStyle = .wheels
        self.startDatePicker.locale = Locale(identifier: "en_US_POSIX")
        self.startDatePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.startDatePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "E, d MMM"
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            let selectedDate = dateFormatter.string(from: self.startDatePicker.date)
            self.startDateLbl.text = selectedDate
            dateFormatter.dateFormat = "dd-MM-yyyy"
            self.start_date = dateFormatter.string(from: self.startDatePicker.date)
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    @IBAction func btnStartTimeAction(_ sender: Any) {
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.startTimePicker.datePickerMode = .time
        self.startTimePicker.preferredDatePickerStyle = .wheels
        self.startTimePicker.locale = Locale(identifier: "en_US_POSIX")
        self.startTimePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.startTimePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "hh:mm a"
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            let selectedTime = dateFormatter.string(from: self.startTimePicker.date)
            self.startTimeLbl.text = selectedTime
            self.start_time = selectedTime
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    @IBAction func btnEndDateAction(_ sender: Any) {
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.endDatePicker.datePickerMode = .date
        self.endDatePicker.preferredDatePickerStyle = .wheels
        self.endDatePicker.locale = Locale(identifier: "en_US_POSIX")
        self.endDatePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.endDatePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "E, d MMM"
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            let selectedDate = dateFormatter.string(from: self.endDatePicker.date)
            self.endDateLbl.text = selectedDate
            dateFormatter.dateFormat = "dd-MM-yyyy"
            self.end_date = dateFormatter.string(from: self.endDatePicker.date)
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    @IBAction func btnEndTimeAction(_ sender: Any) {
        self.view.endEditing(true)
        let alert = UIAlertController(title: "", message: "\n\n\n\n\n\n\n\n", preferredStyle: .actionSheet)
        self.endTimePicker.datePickerMode = .time
        self.endTimePicker.preferredDatePickerStyle = .wheels
        self.endTimePicker.locale = Locale(identifier: "en_US_POSIX")
        self.endTimePicker.frame = CGRect(x: 0, y: 0, width: alert.view.bounds.width - 20, height: 200)
        alert.view.addSubview(self.endTimePicker)
        
        let selectAction = UIAlertAction(title: "Select", style: .default) { _ in
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "hh:mm a"
            dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            let selectedTime = dateFormatter.string(from: self.endTimePicker.date)
            self.endTimeLbl.text = selectedTime
            self.end_time = selectedTime
        }
        
        alert.addAction(selectAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        self.present(alert, animated: true)
    }
    
    @IBAction func btnAddLocationAction(_ sender: Any) {
        let vc = AddLocationVC()
        vc.selectLocation = { location,latitude,longitude in
            self.locationLbl.text = location.title
            self.addressLbl.text = location.subtitle
            self.locationLatitude = latitude
            self.locationLongitude = longitude
            self.locationView.isHidden = false
            self.addLocationView.isHidden = true
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnDismissLocationAction(_ sender: Any) {
        self.locationView.isHidden = true
        self.addLocationView.isHidden = false
        self.locationLatitude = nil
        self.locationLongitude = nil
    }
    
    @IBAction func allDaySwitchAction(_ sender: Any) {
        if self.allDaySwitch.isOn{
            self.endTimeView.isHidden = true
            self.startTimeView.isHidden = true
        }
        else{
            self.endTimeView.isHidden = false
            self.startTimeView.isHidden = false
        }
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}


extension AllCalendarEventVC:AllCalenderEventProtocol{
    func allEventSuccess() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func tokenNil() {    }
    
    func getAllEventsListSuccess() {    }
    
    func getEventIdSuccess() {    }
    
    func editEventSuccess() {    }
    
    func deleteEventSuccess() {    }
    
}

// MARK: - UITextFieldDelegate
extension AllCalendarEventVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        // Block typing if over 50 characters
        return updatedText.count <= 50
    }
}

// MARK: - UITextViewDelegate
extension AllCalendarEventVC: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        self.descriptionPlaceHolderLbl.isHidden = !textView.text.isEmpty
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
        
        // Block typing if over 200 characters
        return updatedText.count <= 200
    }
}

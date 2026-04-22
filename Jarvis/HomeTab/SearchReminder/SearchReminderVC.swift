//
//  SearchReminderVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit

class SearchReminderVC: UIViewController {
    
    @IBOutlet weak var searchReminderTableView: UITableView!
    @IBOutlet weak var searcText: UITextField!
    var colr : [String] = ["color1" , "color2" , "color3" , "color4"]
    var searchTimer: Timer?
    var reminderVM:AddRemainderVM?
    var totalCount: Int = 0
    var isLoading: Bool = false
    var isViewing: Bool = false
    var perPage = 12
    var pageNo = 1
    var getReminderArray = [GetReminderData]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
        self.reminderVM = AddRemainderVM(observer: self)
        self.searcText.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleScreenTap(_:)))
        tapGesture.cancelsTouchesInView = false // Allows table selection to still work
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        self.searchTimer?.invalidate()
        self.searchTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(callSearchAPI), userInfo: nil, repeats: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.callSearchAPI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @objc func handleScreenTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self.view)
        
        self.view.subviews.forEach { subview in
            if let editDeleteView = subview as? EditDeleteView {
                // Hide it only if the tap was OUTSIDE the popup
                if !editDeleteView.frame.contains(location) {
                    editDeleteView.removeFromSuperview()
                }
            }
        }
    }

    
    @objc func callSearchAPI() {
        let query = self.searcText.text ?? ""
        self.pageNo = 1
        self.reminderVM?.getRemainderSearchAPI(search: query,perPAge:self.perPage,pageNo:self.pageNo)
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnCross(_ sender: Any) {
        self.searcText.text = ""
        self.callSearchAPI()
    }
    
    func setUp(){
        self.searchReminderTableView.delegate = self
        self.searchReminderTableView.dataSource = self
        self.searchReminderTableView.register(UINib(nibName: "RemainderTVC", bundle: nil), forCellReuseIdentifier: "RemainderTVC")
    }
    
}


extension SearchReminderVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.getReminderArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RemainderTVC", for: indexPath) as! RemainderTVC
        let reminderDict = self.getReminderArray[indexPath.row]
        cell.meetingLbl.text = reminderDict.title ?? ""
        cell.timeLbl.attributedText = self.attributedLabel(date: self.label(for: Date(timeIntervalSince1970: Double(reminderDict.startEpochTime ?? "0") ?? 0)), time: self.setTimeLbl(from: reminderDict.startEpochTime ?? "0"), image: UIImage(named: "Vector_123")!, type: (self.getRepeatName(from: reminderDict.repeatType ?? 0)))
        cell.redesignLbl.text = reminderDict.description
        cell.redesignLbl.isHidden = (reminderDict.description ?? "") == ""
        cell.btnMoreOptions.isHidden = true
        cell.btnMoreOptions.isHidden = false
        cell.btnMoreOptions.tag = indexPath.row
        cell.btnMoreOptions.addTarget(self, action: #selector(self.btnMoreOption(sender:)), for: .touchUpInside)
        // Loop through colors to pick the correct one
        for (i, colorName) in self.colr.enumerated() {
            if indexPath.item % self.colr.count == i {
                cell.colorView.backgroundColor = UIColor(named: colorName)
                break
            }
        }
        return cell
    }
    
    func label(for date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        
        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            return formatter.string(from: date)
        }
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
    
    func setTimeLbl(from dateString: String) -> String {
        let date = Date(timeIntervalSince1970: Double(dateString) ?? 0)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        return dateFormatter.string(from: date)
    }
    
    func attributedLabel(date: String,time:String, image: UIImage, type:String) -> NSAttributedString {
        // Create an attachment for the image
        let attachment = NSTextAttachment()
        attachment.image = image
        attachment.bounds = CGRect(x: 0, y: 0, width: 10.98, height: 9.2)
        let attachmentString = NSAttributedString(attachment: attachment)
        
        // Combine image + text
        let fullString = NSMutableAttributedString()
        fullString.append(NSAttributedString(string: "\(date) , \(time)  "))
        fullString.append(attachmentString)
        fullString.append(NSAttributedString(string: "  \(type)"))
        return fullString
    }
    
    @objc func btnMoreOption(sender: UIButton) {
        let buttonPosition = sender.convert(sender.bounds.origin, to: self.view)
        var shouldRemove = false
        self.view.subviews.forEach { subview in
            if let editDeleteView = subview as? EditDeleteView {
                if editDeleteView.tag == sender.tag {
                    shouldRemove = true
                    subview.removeFromSuperview()
                } else {
                    subview.removeFromSuperview()
                }
            }
        }
        if !shouldRemove {
            let editDeleteView = EditDeleteView(position: CGPoint(x: buttonPosition.x - 175, y: buttonPosition.y + 20))
            editDeleteView.tag = sender.tag
            editDeleteView.callClosure = { value in
                switch value {
                case 0:
                    let vc = AddRemainderVC()
                    vc.hidesBottomBarWhenPushed = true
                    vc.reminderDetails = self.getReminderArray[sender.tag]
                    self.navigationController?.pushViewController(vc, animated: true)
                    break
                case 1:
                    let vc = DeleteReminderVC()
                    vc.reminderDetails = self.getReminderArray[sender.tag]
                    vc.modalPresentationStyle = .overFullScreen
                    vc.deleteReminder = { id,reminderID,date in
                        self.reminderVM?.deleteReminderIdApi(id: id ?? 0, calendarEventId: reminderID)
                    }
                    self.present(vc, animated: false)
                    break
                default : break
                }
            }
            self.view.addSubview(editDeleteView)
            editDeleteView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                editDeleteView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: buttonPosition.x - 175),
                editDeleteView.topAnchor.constraint(equalTo: self.view.topAnchor, constant: buttonPosition.y + 20),
                editDeleteView.widthAnchor.constraint(equalToConstant: 200),
                editDeleteView.heightAnchor.constraint(equalToConstant: 100)
            ])
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.subviews.forEach { subview in
            if ((subview as? EditDeleteView) != nil) {
                subview.removeFromSuperview()
            }
        }
        if isLoading { return }
        if self.getReminderArray.count < self.totalCount {
            let contentHeight = scrollView.contentSize.height
            let offsetY = scrollView.contentOffset.y
            let height = scrollView.frame.size.height
            
            if offsetY > contentHeight - height {
                pageNo += 1
                isLoading = true
                let query = self.searcText.text ?? ""
                self.reminderVM?.getRemainderSearchAPI(search: query,perPAge:perPage,pageNo:pageNo)
            }
        }
    }
}

extension SearchReminderVC:AddRemainderProtocol{
    
    
    func getReminderSuccess() {
        let fullData = self.reminderVM?.getReminderData ?? []
        self.totalCount = self.reminderVM?.totalCount ?? 0
        
        if pageNo == 1 {
            // Take only the first "perPage" items
            let end = min(perPage, fullData.count)
            self.getReminderArray = Array(fullData.prefix(end))
        } else {
            // Load next chunk
            let start = getReminderArray.count
            let end = min(start + perPage, fullData.count)
            if start < end {
                getReminderArray.append(contentsOf: fullData[start..<end])
            }
        }
        self.isLoading = false
        self.searchReminderTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
        
    }
    
    func deleteReminderIdSuccess(id: Int, calenderId: String?) {
        let filterArray = self.getReminderArray.filter({$0.id != id})
        self.getReminderArray = filterArray
        self.searchReminderTableView.reloadData()
        EventAndTaskManager.shared.deleteAllSeriesReminder(reminderExternalId: calenderId ?? "")
    }
    
    func addRemainderSuccess(id: Int?) {    }
    
    func getReminderIdSuccess() {    }
    
    func updateReminderIdSuccess() {    }
}


// MARK: - UIGestureRecognizerDelegate
extension SearchReminderVC: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Prevent the tap gesture from firing if the user tapped a button
        if touch.view is UIButton {
            return false
        }
        return true
    }
}

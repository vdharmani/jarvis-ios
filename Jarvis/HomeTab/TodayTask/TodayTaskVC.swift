//
//  TodayTaskVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit

class TodayTaskVC: UIViewController {
    @IBOutlet weak var taskTableView: UITableView!
    @IBOutlet weak var completedBtn: UIButton!
    @IBOutlet weak var upcomingBtn: UIButton!
    @IBOutlet weak var todayBtn: UIButton!
    
    var taskVM: AddTaskVM?
    var selectedTask = "0"
    var perPage: Int = 10
    var pageNo: Int = 1
    var totalCount: Int = 0
    var isLoading: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.taskVM = AddTaskVM(observer: self)
        self.setUpConfigure()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.updateTopOptionState()
    }
    
    func setUpConfigure(){
        self.taskTableView.delegate = self
        self.taskTableView.dataSource = self
        self.taskTableView.register(UINib(nibName: "TodayTaskTableCell", bundle: nil), forCellReuseIdentifier: "TodayTaskTableCell")
        // Add this to handle screen taps
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleScreenTap(_:)))
        tapGesture.cancelsTouchesInView = false // Allows table selection to still work
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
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
    
    func updateTopOptionState(){
        self.view.subviews.forEach { subview in
            if ((subview as? EditDeleteView) != nil) {
                subview.removeFromSuperview()
            }
        }
        self.pageNo = 1
        self.totalCount = 0
        if self.selectedTask == "0"{
            self.upcomingBtn.isSelected = false
            self.todayBtn.isSelected = true
            self.completedBtn.isSelected = false
            self.upcomingBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.upcomingBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.todayBtn.backgroundColor = #colorLiteral(red: 1, green: 0.001818200923, blue: 0.004361664876, alpha: 1)
            self.todayBtn.setTitleColor(.white, for: .normal)
            self.completedBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.completedBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.taskVM?.getAllTaskList = []
            self.taskTableView.reloadData()
            self.taskVM?.getAllTaskApi(filter: "0", search_query: "", page_no: self.pageNo, per_page: self.perPage)
        }
        else if self.selectedTask == "1"{
            self.upcomingBtn.isSelected = true
            self.todayBtn.isSelected = false
            self.completedBtn.isSelected = false
            self.upcomingBtn.backgroundColor = #colorLiteral(red: 1, green: 0.001818200923, blue: 0.004361664876, alpha: 1)
            self.upcomingBtn.setTitleColor(.white, for: .normal)
            self.todayBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.completedBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.completedBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.todayBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.taskVM?.getAllTaskList = []
            self.taskTableView.reloadData()
            self.taskVM?.getAllTaskApi(filter: "1", search_query: "", page_no: self.pageNo, per_page: self.perPage)
        }
        else{
            self.upcomingBtn.isSelected = false
            self.todayBtn.isSelected = false
            self.completedBtn.isSelected = true
            self.completedBtn.setTitleColor(.white, for: .normal)
            self.upcomingBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.todayBtn.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1)
            self.todayBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.upcomingBtn.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal)
            self.completedBtn.backgroundColor = #colorLiteral(red: 1, green: 0.001818200923, blue: 0.004361664876, alpha: 1)
            self.taskVM?.getAllTaskList = []
            self.taskTableView.reloadData()
            self.taskVM?.getAllTaskApi(filter: "2", search_query: "", page_no: self.pageNo, per_page: self.perPage)
        }
    }
    
    @IBAction func btnCompleted(_ sender: Any) {
        self.selectedTask = "2"
        self.updateTopOptionState()
        
    }
    
    @IBAction func btnUpcoming(_ sender: Any) {
        self.selectedTask = "1"
        self.updateTopOptionState()
    }
    
    
    @IBAction func btnToday(_ sender: Any) {
        self.selectedTask = "0"
        self.updateTopOptionState()
    }
    
    func updateButtonUI(selectedButton: UIButton, deselectedButtons: [UIButton]) {
        selectedButton.backgroundColor = #colorLiteral(red: 1, green: 0.001818200923, blue: 0.004361664876, alpha: 1) // Red color
        selectedButton.setTitleColor(.white, for: .normal) // White text for selected button
        
        for button in deselectedButtons {
            button.backgroundColor = #colorLiteral(red: 0.07153951377, green: 0.1081815436, blue: 0.1396036744, alpha: 1) // Dark color
            button.setTitleColor(UIColor(red: 156/255, green: 156/255, blue: 156/255, alpha: 1.0), for: .normal) // Gray text for unselected buttons
        }
    }
    
    @IBAction func jBtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnSearch(_ sender: Any) {
        let vc = SearchTaskVC()
        vc.selectedTask = self.selectedTask
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    @IBAction func btnPlus(_ sender: Any) {
        let vc = AddTaskVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension TodayTaskVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.taskVM?.getAllTaskList.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TodayTaskTableCell", for: indexPath) as! TodayTaskTableCell
        let dict = self.taskVM?.getAllTaskList[indexPath.row]
        cell.titleLbl.text = dict?.title ?? ""
        cell.timeLbl.attributedText = self.attributedLabel(date: self.label(for: Date(timeIntervalSince1970: Double(dict?.startEpochTime ?? "0") ?? 0)), time: self.setTimeLbl(from: dict?.startEpochTime ?? "0"), image: UIImage(named: "Vector_123")!, type: (self.getRepeatName(from: dict?.repeatType ?? 0)))
        cell.descriptionLbl.text = dict?.description
        cell.descriptionLbl.isHidden = (dict?.description ?? "") == ""
        cell.btnEdit.isHidden = self.selectedTask == "2"
        cell.btnEdit.tag = indexPath.row
        cell.btnEdit.addTarget(self, action: #selector(self.btnEdit(sender:)), for: .touchUpInside)
        cell.btnDelete.isHidden = self.selectedTask != "2"
        cell.btnDelete.tag = indexPath.row
        cell.btnDelete.addTarget(self, action: #selector(self.btnDelete(sender:)), for: .touchUpInside)
        cell.btnMarkComplete.tag = indexPath.row
        cell.btnMarkComplete.addTarget(self, action: #selector(self.btnMarkComplete(sender:)), for: .touchUpInside)
        if self.selectedTask == "2"{
            cell.btnMarkComplete.isHidden = true
        }
        else{
            cell.btnMarkComplete.isHidden = Date() <= Date(timeIntervalSince1970: Double(dict?.startEpochTime ?? "0") ?? 0)
        }
        return cell
    }
    
    @objc func btnMarkComplete(sender: UIButton) {
        let dict = self.taskVM?.getAllTaskList[sender.tag]
        self.taskVM?.completeTaskIdApi(id: dict?.id ?? 0, calendarId: dict?.calendarId ?? "", date: Date(timeIntervalSince1970: Double(dict?.startEpochTime ?? "0") ?? 0))
    }
    
    @objc func btnDelete(sender: UIButton) {
        let vc = DeleteTaskVC()
        vc.taskDetails = self.taskVM?.getAllTaskList[sender.tag]
        vc.thisTaskOnly = { taskID, calendarId, date in
            self.taskVM?.deleteTaskIdApi(id: taskID, calendarId: calendarId,allSeriesDelete: false,date: date)
        }
        vc.allSeries = { taskID, calendarId, Date in
            self.taskVM?.deleteTaskIdApi(id: taskID, calendarId: calendarId,allSeriesDelete: true,date: Date)
        }
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: false)
    }
    
    
    @objc func btnEdit(sender: UIButton) {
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
                    let vc = AddTaskVC()
                    vc.taskDetails = self.taskVM?.getAllTaskList[sender.tag]
                    self.navigationController?.navigationBar.isHidden = true
                    self.navigationController?.pushViewController(vc, animated: true)
                    break
                case 1:
                    let vc = DeleteTaskVC()
                    vc.taskDetails = self.taskVM?.getAllTaskList[sender.tag]
                    vc.thisTaskOnly = { taskID, calendarId, date in
                        self.taskVM?.deleteTaskIdApi(id: taskID, calendarId: calendarId,allSeriesDelete: false,date: date)
                    }
                    vc.allSeries = { taskID, calendarId, date in
                        self.taskVM?.deleteTaskIdApi(id: taskID, calendarId: calendarId,allSeriesDelete: true,date: date)
                    }
                    vc.modalPresentationStyle = .overFullScreen
                    self.present(vc, animated: false)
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
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.subviews.forEach { subview in
            if ((subview as? EditDeleteView) != nil) {
                subview.removeFromSuperview()
            }
        }
        if self.isLoading { return }
        if (self.taskVM?.getAllTaskList.count ?? 0) < self.totalCount {
            let contentHeight = scrollView.contentSize.height
            let offsetY = scrollView.contentOffset.y
            let height = scrollView.frame.size.height
            
            if offsetY > contentHeight - height {
                self.pageNo += 1
                self.isLoading = true
                self.taskVM?.getAllTaskApi(filter: self.selectedTask, search_query: "", page_no: self.pageNo, per_page: self.perPage)
            }
        }
    }
}

extension TodayTaskVC:AddTaskProtocol{
    
    func deleteTaskIdSuccess(calendarId:String,allSeriesDelete:Bool,date:Date,id:Int) {
        self.updateTopOptionState()
        EventAndTaskManager.shared.deleteTask(on: date, calendarId: calendarId, allSeriesDelete: allSeriesDelete)
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func getAllTaskSuccess(filter:String) {
        self.isLoading = false
        self.totalCount = self.taskVM?.total_count ?? 0
        if self.selectedTask == "0"{
            self.taskTableView.setEmptyMessage((self.taskVM?.getAllTaskList.count ?? 0) == 0 ? "No Active Tasks." : "")
        }
        else if self.selectedTask == "1"{
            self.taskTableView.setEmptyMessage((self.taskVM?.getAllTaskList.count ?? 0) == 0 ? "No Upcoming Tasks." : "")
        }
        else{
            self.taskTableView.setEmptyMessage((self.taskVM?.getAllTaskList.count ?? 0) == 0 ? "No Completed Tasks." : "")
        }

        self.taskTableView.reloadData()
    }
    
    func completeTask(calendarId: String, date: Date, id: Int) {
        let filterArray = self.taskVM?.getAllTaskList.filter({$0.id != id})
        self.taskVM?.getAllTaskList = filterArray ?? []
        self.taskTableView.reloadData()
        EventAndTaskManager.shared.markCompleteTask(on: date, calendarId: calendarId)
    }
    
    func getTaskIdSuccess() {    }
    
    func updateTaskIdSuccess() {    }
    
    func editTaskSuccess() {    }
    
    func addTaskSuccess(dict: AddTaskData?) {    }
    
    func addTaskSuccess() {    }
}
// MARK: - UIGestureRecognizerDelegate
extension TodayTaskVC: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Prevent the tap gesture from firing if the user tapped a button
        if touch.view is UIButton {
            return false
        }
        return true
    }
}

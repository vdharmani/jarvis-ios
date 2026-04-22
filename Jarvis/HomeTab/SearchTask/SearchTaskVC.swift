//
//  SearchTaskVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit

class SearchTaskVC: UIViewController {
    @IBOutlet weak var searchTableView: UITableView!
    @IBOutlet weak var searchText: UITextField!

    var selectedTask = String()
    var taskVM: AddTaskVM?
    var searchTimer: Timer?
    var perPage: Int = 5
    var pageNo: Int = 1
    var total_count: Int = 0
    var per_page: Int?
    var isLoading: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
        self.taskVM = AddTaskVM(observer: self)
        self.searchText.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.taskVM?.getAllTaskApi(filter: self.selectedTask, search_query: self.searchText.text ?? "", page_no: self.pageNo, per_page: self.perPage)
    }
    
    func setUp(){
        self.searchTableView.delegate = self
        self.searchTableView.dataSource = self
        self.searchTableView.register(UINib(nibName: "TodayTaskTableCell", bundle: nil), forCellReuseIdentifier: "TodayTaskTableCell")
        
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

    
    @objc func textFieldDidChange(_ textField: UITextField) {
        self.searchTimer?.invalidate() // Cancel previous timer
        self.searchTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(callSearchAPI), userInfo: nil, repeats: false)
    }
    
    @IBAction func btnCross(_ sender: Any) {
        self.searchText.text = ""
        self.callSearchAPI()
    }
    
    @objc func callSearchAPI() {
        let query = self.searchText.text ?? ""
        self.taskVM?.getAllTaskApi(filter: self.selectedTask, search_query: query, page_no: pageNo, per_page: perPage)
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension SearchTaskVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.taskVM?.getAllTaskList.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TodayTaskTableCell", for: indexPath) as! TodayTaskTableCell
        let dict = self.taskVM?.getAllTaskList[indexPath.row]
        cell.titleLbl.text = dict?.title ?? ""
        cell.timeLbl.attributedText = self.attributedLabel(date: self.label(for: Date(timeIntervalSince1970: Double(dict?.startEpochTime ?? "0") ?? 0)), time: (dict?.startTime ?? ""), image: UIImage(named: "Vector_123")!, type: (self.getRepeatName(from: dict?.repeatType ?? 0)))
        cell.descriptionLbl.text = dict?.description
        cell.descriptionLbl.isHidden = (dict?.description ?? "") == ""
        cell.btnEdit.tag = indexPath.row
        cell.btnEdit.addTarget(self, action: #selector(self.btnEdit(sender:)), for: .touchUpInside)
        cell.btnDelete.isHidden = self.selectedTask != "2"
        cell.btnEdit.isHidden = self.selectedTask == "2"
        cell.btnDelete.tag = indexPath.row
        cell.btnDelete.addTarget(self, action: #selector(self.btnDelete(sender:)), for: .touchUpInside)
        cell.btnMarkComplete.isHidden = Date() > Date(timeIntervalSince1970: Double(dict?.startEpochTime ?? "0") ?? 0)
        cell.btnMarkComplete.tag = indexPath.row
        cell.btnMarkComplete.addTarget(self, action: #selector(self.btnDelete(sender:)), for: .touchUpInside)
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
                    vc.allSeries = { taskID, calendarId, Date in
                        self.taskVM?.deleteTaskIdApi(id: taskID, calendarId: calendarId,allSeriesDelete: true,date: Date)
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
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {    }
    
    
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
        
        if self.taskVM?.getAllTaskList.count ?? 0 < self.total_count {
            let contentHeight = scrollView.contentSize.height
            let offsetY = scrollView.contentOffset.y
            let height = scrollView.frame.size.height
            
            if offsetY > contentHeight - height {
                self.pageNo += 1
                self.isLoading = true
                self.taskVM?.getAllTaskApi(filter: self.selectedTask, search_query: self.searchText.text ?? "", page_no: pageNo, per_page: perPage)
            }
        }
    }
    
}

extension SearchTaskVC:AddTaskProtocol{
    func completeTask(calendarId: String, date: Date, id: Int) {
        let filterArray = self.taskVM?.getAllTaskList.filter({$0.id != id}) ?? []
        self.taskVM?.getAllTaskList = filterArray
        self.searchTableView.reloadData()
    }
    
    func deleteTaskIdSuccess(calendarId:String,allSeriesDelete:Bool,date:Date,id:Int) {
        EventAndTaskManager.shared.deleteTask(on: date, calendarId: calendarId, allSeriesDelete: allSeriesDelete)
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func getAllTaskSuccess(filter: String) {
        self.searchTableView.reloadData()
    }
    
    func editTaskSuccess() {    }
    
    func addTaskSuccess(dict: AddTaskData?) {   }
    
    func addTaskSuccess() {    }
    
    func getTaskIdSuccess() {    }
    
    func updateTaskIdSuccess() {    }
    
    func deleteTaskIdSuccess() {    }
}

// MARK: - UIGestureRecognizerDelegate
extension SearchTaskVC: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Prevent the tap gesture from firing if the user tapped a button
        if touch.view is UIButton {
            return false
        }
        return true
    }
}

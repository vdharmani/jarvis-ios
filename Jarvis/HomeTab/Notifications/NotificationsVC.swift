//
//  NotificationsVC.swift
//  Jarvis
//
//  Created by dr mac on 29/01/25.
//

import UIKit

class NotificationsVC: UIViewController {
    @IBOutlet weak var noNotification:UIImageView!
    @IBOutlet weak var notifyTableView:UITableView!
    var notifyVM:NotificationsVM?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.noNotification.isHidden = true
        self.notifyVM = NotificationsVM(observer: self)
        self.setUp()
        self.notificationList()
    }
    
    func notificationList(){
        self.notifyVM?.getNotifcationApi()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    
    func setUp(){
        self.notifyTableView.delegate = self
        self.notifyTableView.dataSource = self
        self.notifyTableView.register(UINib(nibName: "NotificationCell", bundle: nil), forCellReuseIdentifier: "NotificationCell")
    }

    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSeting(_ sender: Any){
        let vc = NotificationsSettingVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }

}

extension NotificationsVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.notifyVM?.notifyData?.count ?? 0//notifiyArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationCell", for: indexPath) as! NotificationCell
        let dict = self.notifyVM?.notifyData?[indexPath.row]
        cell.titleLbl.text = dict?.objectDetail?.title ?? ""
        if dict?.type == 2 {
            cell.notifyImg.image = UIImage(named: "Task")
        }else{
            cell.notifyImg.image = UIImage(named: "Reminder")
        }
        cell.timeLbl.text = self.label(for: Date(timeIntervalSince1970: TimeInterval(dict?.objectDetail?.startEpochTime ?? "0") ?? 0))
        cell.detailLbl.text = dict?.objectDetail?.description ?? ""
        return cell
    }
    
    func label(for date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        
        if calendar.isDateInYesterday(date) {
            return "Yesterday, \(self.setTimeLbl(for: date))"
        } else if calendar.isDateInToday(date) {
            return "Today, \(self.setTimeLbl(for: date))"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow, \(self.setTimeLbl(for: date))"
        } else {
            return   formatter.string(from: date) + ", " + (self.setTimeLbl(for: date))
        }
    }
    
    func setTimeLbl(for date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        return dateFormatter.string(from: date)
    }
    
}


extension NotificationsVC: NotificationProtocol{
    func updateNotifySuccess() {
        self.noNotification.isHidden = self.notifyVM?.notifyData?.count != 0
        self.notifyTableView.reloadData()
    }
    
    func notifyIdsuccess() {
        self.noNotification.isHidden = self.notifyVM?.notifyData?.count != 0
        self.notifyTableView.reloadData()
    }
    
    func deleteNotificationSuccess() {
        self.noNotification.isHidden = self.notifyVM?.notifyData?.count != 0
        self.notifyTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()

    }
}

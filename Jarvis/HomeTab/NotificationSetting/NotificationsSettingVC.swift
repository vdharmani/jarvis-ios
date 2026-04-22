//
//  NotificationsSettingVC.swift
//  Jarvis
//
//  Created by dr mac on 29/01/25.
//

import UIKit

class NotificationsSettingVC: UIViewController, NotificationSettingProtocol {
    func notificationListSuccess() {
        self.data = self.viewModel?.data
        self.loadInitialValues()

    }
    
    func notifiSettingSuccess() {
       print("UPdateSettings")
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
    @IBOutlet weak var reminderSwitch: UISwitch!
    @IBOutlet weak var comunicationSwitch: UISwitch!
    @IBOutlet weak var announcemntSwitch: UISwitch!
    var viewModel: NotificationSettingVM?
    var data:NotiifcationSettingData?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.viewModel = NotificationSettingVM(observer: self)
        //        JarvisVoiceManager.shared.delegate = self
        //        JarvisVoiceManager.shared.requestPermissions { granted in
        //        if granted {
        //        JarvisVoiceManager.shared.startListening()
        //                 } else {
        //        print("Mic or speech permission denied.")
        //                 }
        //             }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.viewModel?.getUserNotificationListApi()
    }
    
    
    func loadInitialValues() {
        guard let data = data else { return }
        
        announcemntSwitch.isOn = (data.notifyAnnoucements == 1)
        comunicationSwitch.isOn = (data.notifyCommunication == 1)
        reminderSwitch.isOn = (data.notifyReminders == 1)
        
        updateAnnouncementAppearance()
        updateCommunicationAppearance()
        updateReminderAppearance()
    }
    
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnReminderSwitch(_ sender: Any) {
        updateReminderAppearance()
        hitAPI()
    }
    
    @IBAction func btnComunicationSwitch(_ sender: Any) {
        updateCommunicationAppearance()
        hitAPI()
    }
    
    @IBAction func btnAnnouncemntSwitch(_ sender: Any) {
        updateAnnouncementAppearance()
        hitAPI()
    }
    
    // MARK: - Hit API
    func hitAPI() {
        let params: [String: Any] = [
            "notify_annoucements": announcemntSwitch.isOn ? "1" : "0",
            "notify_communication": comunicationSwitch.isOn ? "1" : "0",
            "notify_reminders": reminderSwitch.isOn ? "1" : "0"
        ]
        
        print("Sending Params:", params)
        viewModel?.updateNotifiationSettingApi(params: params)
    }
    
    func updateReminderAppearance() {
        if reminderSwitch.isOn {
            reminderSwitch.onTintColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1)
            reminderSwitch.backgroundColor = .clear
        } else {
            reminderSwitch.onTintColor = .clear
            reminderSwitch.backgroundColor = #colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1)
        }
        reminderSwitch.layer.cornerRadius = reminderSwitch.frame.height / 2
        reminderSwitch.clipsToBounds = true
    }
    func updateAnnouncementAppearance() {
        if announcemntSwitch.isOn {
            announcemntSwitch.onTintColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1)
            announcemntSwitch.backgroundColor = .clear
        } else {
            announcemntSwitch.onTintColor = .clear
            announcemntSwitch.backgroundColor = #colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1)
        }
        announcemntSwitch.layer.cornerRadius = announcemntSwitch.frame.height / 2
        announcemntSwitch.clipsToBounds = true
    }
    
    func updateCommunicationAppearance() {
        if comunicationSwitch.isOn {
            comunicationSwitch.onTintColor = #colorLiteral(red: 0.8794377446, green: 0.1030953899, blue: 0.1445605457, alpha: 1)
            comunicationSwitch.backgroundColor = .clear
        } else {
            comunicationSwitch.onTintColor = .clear
            comunicationSwitch.backgroundColor = #colorLiteral(red: 0.8039215803, green: 0.8039215803, blue: 0.8039215803, alpha: 1)
        }
        comunicationSwitch.layer.cornerRadius = comunicationSwitch.frame.height / 2
        comunicationSwitch.clipsToBounds = true
    }
}

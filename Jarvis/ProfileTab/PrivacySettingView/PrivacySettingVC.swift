//
//  PrivacySettingVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class PrivacySettingVC: UIViewController, PrivacySettingProtocol {
    func listSuccess() {
        update()
    }
    
    func privacySuccess() {
        update()
    }
    
    func update(){
        self.notifyData = self.privacyVM?.notifyData
        guard let data = notifyData else { return }
        preferenceDict["notify_location"] = data.notifyLocation ?? 0
        preferenceDict["notify_microphone"] = data.notifyMicrophone ?? 0
        preferenceDict["notify_notification"] = data.notifyNotification ?? 0
        print("Loaded from API:", preferenceDict)
        tableViewPrivacySettings.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
    //MARK: - IB Outlets----
    @IBOutlet weak var tableViewPrivacySettings: UITableView!
    
    var settingsArray = ["Location", "Microphone", "Notifications"]
    var privacyVM:PrivacySettingVM?
    var data:ProfileData?
    var notifyData:NotiifcationSettingData?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        registerTableView()
        self.privacyVM = PrivacySettingVM(observer: self)
    }
    
    //MARK: - LifeCycle Methods ------
    
    func registerTableView(){
        tableViewPrivacySettings.dataSource = self
        tableViewPrivacySettings.dataSource = self
        tableViewPrivacySettings.register(UINib(nibName: "PrivacySettingTVC", bundle: nil), forCellReuseIdentifier: "PrivacySettingTVC")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.privacyVM?.getUserNotificationListApi()
        
    }
    
    //MARK: - Button Actions ------
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    var preferenceDict: [String: Int] = [
        "notify_location": 0,
        "notify_microphone": 0,
        "notify_notification": 0
    ]
    
}

//MARK: - Extension for TableView ------
extension PrivacySettingVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableViewPrivacySettings.dequeueReusableCell(withIdentifier: "PrivacySettingTVC", for: indexPath) as! PrivacySettingTVC
        cell.lblPrivacySettings.text = settingsArray[indexPath.row]
        let key: String
        switch indexPath.row {
        case 0: key = "notify_location"
        case 1: key = "notify_microphone"
        case 2: key = "notify_notification"
        default: key = ""
        }
        
        cell.switchbutton.isOn = preferenceDict[key] == 1
        cell.updateSwitchAppearance()
        
        // Callback
        cell.switchChanged = { [weak self] isOn in
            guard let self = self else { return }
            
            self.preferenceDict[key] = isOn ? 1 : 0
            
            UserDefaults.standard.set(isOn ? 1 : 0, forKey: key)
            
            // Update microphone permission
            if key == "notify_microphone" {

            }
            print("Updated:", self.preferenceDict)
            self.privacyVM?.privacySettingApi(params: self.preferenceDict)
        }
        
        return cell
    }
    
    
}

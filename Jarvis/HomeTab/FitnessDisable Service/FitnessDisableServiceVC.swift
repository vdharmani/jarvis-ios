//
//  FitnessDisableServiceVC.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class FitnessDisableServiceVC: UIViewController {

    @IBOutlet weak var tableHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var fitnessTableView: UITableView!
    var settingsArray = ["Location", "Microphone", "Notification"]
    override func viewDidLoad() {
        super.viewDidLoad()
        registerTableView()
//        JarvisVoiceManager.shared.delegate = self
//        JarvisVoiceManager.shared.requestPermissions { granted in
//        if granted {
//        JarvisVoiceManager.shared.startListening()
//                 } else {
//        print("Mic or speech permission denied.")
//                 }
//             }
    }
    
    func registerTableView(){
        fitnessTableView.dataSource = self
        fitnessTableView.dataSource = self
        fitnessTableView.register(UINib(nibName: "PermissionsTVC", bundle: nil), forCellReuseIdentifier: "PermissionsTVC")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    

    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func jbtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnDisable(_ sender: Any) {
        let vc = FitnessDisableVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
extension FitnessDisableServiceVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PermissionsTVC", for: indexPath) as! PermissionsTVC
        cell.lblSettings.text = settingsArray[indexPath.row]
        DispatchQueue.main.async {
            self.tableHeightConstant.constant = self.fitnessTableView.contentSize.height
        }
        return cell
    }
}

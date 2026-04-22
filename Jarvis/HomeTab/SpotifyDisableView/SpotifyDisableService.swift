//
//  SpotifyDisableService.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/01/25.
//

import UIKit

class SpotifyDisableService: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var tableviewHeight: NSLayoutConstraint!
    
    var settingsArray = ["Location", "Microphone", "Notification"]
    override func viewDidLoad() {
        super.viewDidLoad()
        registerTableView()
        self.navigationController?.navigationBar.isHidden = true
    }
    
    
    func registerTableView(){
        tableView.dataSource = self
        tableView.dataSource = self
        tableView.register(UINib(nibName: "PermissionsTVC", bundle: nil), forCellReuseIdentifier: "PermissionsTVC")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    

    @IBAction func jBtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDisableServiceAction(_ sender: Any) {
        let vc = DisableServiceVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
extension SpotifyDisableService: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
   
        let cell = tableView.dequeueReusableCell(withIdentifier: "PermissionsTVC", for: indexPath) as! PermissionsTVC
        cell.lblSettings.text = settingsArray[indexPath.row]
        DispatchQueue.main.async {
            self.tableviewHeight.constant = self.tableView.contentSize.height
        }
        return cell
    }
    
    
}

//
//  OptionsVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class OptionsVC: UIViewController {
    
    @IBOutlet weak var tableViewoptions: UITableView!
    var selectedIndex: IndexPath?
    override func viewDidLoad() {
        super.viewDidLoad()
        registerTableView()
    }
    
    
    func registerTableView(){
        tableViewoptions.delegate = self
        tableViewoptions.dataSource = self
        tableViewoptions.register(UINib(nibName: "OptionsTVC", bundle: nil), forCellReuseIdentifier: "OptionsTVC")
    }
    
    @IBAction func btnCancelAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnBetterAction(_ sender: UIButton) {
        if self.selectedIndex != nil{
            sender.isUserInteractionEnabled = false
            let vc = SetUpFeature()
            self.navigationController?.pushViewController(vc, animated: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
                sender.isUserInteractionEnabled = true

            })
        }
        else{
            NotificationAlert.notificationAlert(titles:ConstantStringMsg.selectOption)
        }
    }
}
extension OptionsVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableViewoptions.dequeueReusableCell(withIdentifier: "OptionsTVC", for: indexPath) as! OptionsTVC
        

        if selectedIndex == indexPath {
                cell.selectedCircle.image = UIImage(named: "reddot")
            } else {
                cell.selectedCircle.image = UIImage(named: "circle")
            }

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath
        tableViewoptions.reloadData()
    }
    
}

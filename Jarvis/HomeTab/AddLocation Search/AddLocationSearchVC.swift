//
//  AddLocationSearchVC.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class AddLocationSearchVC: UIViewController {

    @IBOutlet weak var locationTableView: UITableView!
    @IBOutlet weak var searchText: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        setUp()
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
    }
    


    func setUp(){
        locationTableView.delegate = self
        locationTableView.dataSource = self
        locationTableView.register(UINib(nibName: "AddLocationTableCell", bundle: nil), forCellReuseIdentifier: "AddLocationTableCell")
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func jBtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnCross(_ sender: Any) {
        self.searchText.text = ""
    }
    
    @IBAction func btnSave(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
extension AddLocationSearchVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell =  tableView.dequeueReusableCell(withIdentifier: "AddLocationTableCell", for: indexPath) as! AddLocationTableCell
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
}

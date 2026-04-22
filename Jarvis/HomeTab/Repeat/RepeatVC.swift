//
//  RepeatVC.swift
//  Jarvis
//
//  Created by dr mac on 29/01/25.
//

import UIKit

class RepeatVC: UIViewController {
    
    @IBOutlet weak var repeatTableView: UITableView!
    var selectedDataCallback: ((String,String) -> Void)?
    var dataArray = [("Does not repeat","0"), ("Daily","2"), ("Weekly","3"),("Monthly","4"),("Yearly","5")]
    var selectedData = String()
    var selectedDataId = String()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
    }
    
    func setUp(){
        self.repeatTableView.delegate = self
        self.repeatTableView.dataSource = self
        self.repeatTableView.register(UINib(nibName: "RepeatTableCell", bundle: nil), forCellReuseIdentifier: "RepeatTableCell")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func btnDelete(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension RepeatVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        self.dataArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RepeatTableCell", for: indexPath) as! RepeatTableCell
        cell.repeatLbl.text = self.dataArray[indexPath.row].0
        if indexPath.row == 5 {
            cell.dashLbl.isHidden = true
        }else{
            cell.dashLbl.isHidden = false
        }
        
        if self.selectedDataId == self.dataArray[indexPath.row].1 {
            cell.tickImage.isHidden = false
        }
        else{
            cell.tickImage.isHidden = true
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedData = self.dataArray[indexPath.row].0
        self.selectedDataId = self.dataArray[indexPath.row].1
        self.selectedDataCallback?(self.selectedData, self.selectedDataId)
        self.repeatTableView.reloadData()
        self.navigationController?.popViewController(animated: true)
    }
    
}

//
//  AddFamilyProfileVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 15/01/25.
//

import UIKit

class AddFamilyProfileVC: UIViewController {

    @IBOutlet weak var familyTableView: UITableView!
    @IBOutlet weak var lblUserName: UILabel!
    @IBOutlet weak var tableHeight: NSLayoutConstraint!
    var allowNotification:String?
    var addProfileVm:AddFamilyProfileVM?
    var onboardingDataListArray: [MembersProfile]?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.addProfileVm = AddFamilyProfileVM(observer: self)
        self.navigationController?.navigationBar.isHidden = true
        setUp()
        self.familyTableView.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }

    func setUp(){
        familyTableView.delegate = self
        familyTableView.dataSource = self
        familyTableView.register(UINib(nibName: "FamilyTableCell", bundle: nil), forCellReuseIdentifier: "FamilyTableCell")
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
         if(keyPath == "contentSize"){
             if let newvalue = change?[.newKey]
             {
                 DispatchQueue.main.async {
                 let newsize  = newvalue as! CGSize
                 self.tableHeight.constant = newsize.height
                 }

             }
         }
     }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.addProfileVm?.addFamilyOnBoardingListApi()
    }

   
    @IBAction func btnAddAction(_ sender: Any) {
        
    }
    
    @IBAction func btnRemindAction(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.addProfileVm?.addFamilyOnBoardingApi(addRemind: "1")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: {
            sender.isUserInteractionEnabled = true

        })
    }
    
    
    @IBAction func btnAgreeAction(_ sender: Any) {
        self.addProfileVm?.addFamilyOnBoardingApi(addRemind: "0")
        
    }
}

extension AddFamilyProfileVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let hh = onboardingDataListArray
        return hh?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FamilyTableCell") as! FamilyTableCell
        let dict = onboardingDataListArray?[indexPath.row]
        cell.nameLbl.text = "\(dict?.firstName ?? "") \(dict?.lastName ?? "")"
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
}


extension AddFamilyProfileVC:AddFamilyProfileProtocol{
   
    func onBoardingDetails(details:[MembersProfile]) {
        self.onboardingDataListArray = details
        DispatchQueue.main.async {
            self.familyTableView.reloadData()
        }
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func OnboardigSuccess() {
        
        let vc = JarvisReadyVC()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}


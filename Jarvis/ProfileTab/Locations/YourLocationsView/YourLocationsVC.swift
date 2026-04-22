//
//  YourLocationsVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit

class YourLocationsVC: UIViewController {
   
    
  
    

    
    
    @IBOutlet weak var tableViewLocation: UITableView!
       
//    var locationArray = ["Home Address", "Work Address", "Other Locations"]
    var locationArray: [String] = ["Other Locations"]
    var locationVm:LocationVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.locationVm = LocationVM(observer: self)
        registerTableView()
        self.locationVm?.getLocationTypeApi()
    }
    func registerTableView(){
        tableViewLocation.delegate = self
        tableViewLocation.dataSource = self
        tableViewLocation.register(UINib(nibName: "LocationTVC", bundle: nil), forCellReuseIdentifier: "LocationTVC")
    }
    
    @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension YourLocationsVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return locationArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableViewLocation.dequeueReusableCell(withIdentifier: "LocationTVC", for: indexPath) as! LocationTVC
        cell.lblLocations.text = locationArray[indexPath.row]
        cell.selectionStyle = .none
        cell.addbtn.tag = indexPath.row
        cell.addbtn.addTarget(self, action: #selector(addAction), for: .touchUpInside)
        return cell
    }
    @objc func addAction(){
        let vc = AddLocationVC()
        self.tabBarController?.tabBar.isHidden = false
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == locationArray.count - 1{
            let vc = OthersVC()
            vc.onSaveFitness = { check in
            self.locationVm?.getLocationTypeApi()
            }
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            present(vc, animated: true, completion: nil)
        }else{
//            let vc = YourLocationEditVC()
//            vc.hidesBottomBarWhenPushed = true
//            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}

extension YourLocationsVC:LocationProtocol{
    func addOtherLocationSuccess() {
        ""
    }
    
//    func getLocationTypeSuccess() {
//        guard let locationData = self.locationVm?.getLoccationData, !locationData.isEmpty else {
//            self.locationArray = ["Other Locations"] // Show only "Other Locations" if no data
//            DispatchQueue.main.async {
//                self.tableViewLocation.reloadData()
//            }
//            return
//        }
//
//        let locations = locationData.flatMap { $0.locations }
//        
//        self.locationArray = locations + ["Other Locations"]
//
//        DispatchQueue.main.async {
//            self.tableViewLocation.reloadData()
//        }
//    }

    func getLocationTypeSuccess() {
        guard let locationData = self.locationVm?.getLoccationData, !locationData.isEmpty else {
            self.locationArray = ["Other Locations"]
            DispatchQueue.main.async {
            self.tableViewLocation.reloadData()
            }
            return
        }
        let locations = locationData.flatMap { $0.locations.keys }
        self.locationArray = Array(Set(locations)) + ["Other Locations"]
        DispatchQueue.main.async {
            self.tableViewLocation.reloadData()
        }
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func addUserLocationSpecificTypeSuccess() {
        ""
    }
    func deleteAddressSucess() {
        ""
    }
    
    func makeAddressDefaultSuccess() {
        ""
    }
}

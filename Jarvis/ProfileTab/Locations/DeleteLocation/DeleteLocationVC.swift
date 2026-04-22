//
//  DeleteLocationVC.swift
//  Jarvis
//
//  Created by dr mac on 03/02/25.
//

import UIKit

class DeleteLocationVC: UIViewController {
    
    @IBOutlet weak var deleteTableView: UITableView!
    var locationVm:LocationVM?

    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        registerTableHeaderFooterView()
        self.locationVm = LocationVM(observer: self)
        self.locationVm?.getLocationTypeApi()
    }
    func setup(){
        deleteTableView.delegate = self
        deleteTableView.dataSource = self
        deleteTableView.register(UINib(nibName: "DeleteLocationCell", bundle: nil), forCellReuseIdentifier: "DeleteLocationCell")
    }
    func registerTableHeaderFooterView(){
        self.deleteTableView.register(UINib(nibName: "DeleteLocationView", bundle: nil), forHeaderFooterViewReuseIdentifier: "DeleteLocationView")
    }
    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnDone(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
extension DeleteLocationVC:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.locationVm?.getLoccationData?.count ?? 0
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let locationData = self.locationVm?.getLoccationData,
        locationData.count > section else { return 0 }
        let location = locationData[section]
        let allLocations = location.locations.flatMap { $0.value }
        return allLocations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DeleteLocationCell", for: indexPath) as! DeleteLocationCell
        guard let locationData = self.locationVm?.getLoccationData,
      locationData.count > indexPath.section else { return cell }
        
        let location = locationData[indexPath.section]
        let allLocations = location.locations.flatMap { $0.value }
        
        
        cell.deleteBtn.tag = indexPath.section * 1000 + indexPath.row
        cell.deleteBtn.addTarget(self, action: #selector(deleteCell(_:)), for: .touchUpInside)
        
        if indexPath.row < allLocations.count {
            let work = allLocations[indexPath.row]
            cell.titleLbl.text = work.name ?? "No Address"
        }
       
        return cell
        
    }
    @objc func deleteCell(_ sender: UIButton) {
        let section = sender.tag / 1000
        let row = sender.tag % 1000
        let indexPath = IndexPath(row: row, section: section)
        guard let locationData = self.locationVm?.getLoccationData,
        locationData.count > section else { return }
        let location = locationData[section]
        let allLocations = location.locations.flatMap { $0.value }
        guard row < allLocations.count, let locationID = allLocations[row].id else { return }
        let passId = String(allLocations[row].id ?? 0)
        self.locationVm?.deleteSpecificAddressApi(id: passId)
    }


    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc =  EditLocationVC()
        self.tabBarController?.tabBar.isHidden = false
         self.navigationController?.pushViewController(vc, animated: true)
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "DeleteLocationView") as? DeleteLocationView
        guard let locationData = self.locationVm?.getLoccationData,
              locationData.count > section else { return nil }
        let location = locationData[section]
        let locationTypeNames = location.locations.keys.joined(separator: ", ") // Show multiple location types
        header?.locationLbl.text = locationTypeNames
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 60
    }
}

extension DeleteLocationVC:LocationProtocol{
    func deleteAddressSucess() {
        self.locationVm?.getLocationTypeApi()
    }
    
    func makeAddressDefaultSuccess() {
        print("")
    }
    
    func addOtherLocationSuccess() {
        print("")
    }
    
    func getLocationTypeSuccess() {
        self.locationVm?.getLoccationData
        self.deleteTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func addUserLocationSpecificTypeSuccess() {
        print("")
    }
}

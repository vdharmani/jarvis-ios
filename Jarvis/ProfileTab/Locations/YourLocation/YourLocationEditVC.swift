//
//  YourLocationEditVC.swift
//  Jarvis
//
//  Created by dr mac on 04/02/25.
//

import UIKit

class YourLocationEditVC: UIViewController {

    @IBOutlet weak var loctEditTableView: UITableView!
    var locationVm:LocationVM?
    override func viewDidLoad() {
        super.viewDidLoad()
        setUp()
        self.locationVm = LocationVM(observer: self)
     
             
    }
    
    func setUp(){
        loctEditTableView.delegate = self
        loctEditTableView.dataSource = self
        loctEditTableView.register(UINib(nibName: "YourLocationEditTableCell", bundle: nil), forCellReuseIdentifier: "YourLocationEditTableCell")
        loctEditTableView.register(UINib(nibName: "YourLocationEditView", bundle: nil), forHeaderFooterViewReuseIdentifier: "YourLocationEditView")
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.locationVm?.getLocationTypeApi()

    }
    @IBAction func btnEdit(_ sender: Any) {
        let vc = DeleteLocationVC()
        self.tabBarController?.tabBar.isHidden = false
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
   
}
extension YourLocationEditVC:UITableViewDelegate,UITableViewDataSource{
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
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "YourLocationEditTableCell", for: indexPath) as! YourLocationEditTableCell
          guard let locationData = self.locationVm?.getLoccationData,
          locationData.count > indexPath.section else { return cell }
          let location = locationData[indexPath.section]
          let allLocations = location.locations.flatMap { $0.value } // Extracts all locations in the section
          if indexPath.row < allLocations.count {
              let work = allLocations[indexPath.row]
              cell.addressLbl.text = work.name ?? "No Address"
              if work.isDefault == 0 {
                  cell.dotundotImg.image = UIImage(named: "blankDot")
              }else{
                  cell.dotundotImg.image = UIImage(named: "reddot")
              }
          }
          cell.deleteBtn.tag = indexPath.section * 1000 + indexPath.row
          cell.deleteBtn.addTarget(self, action: #selector(deleteCell(_:)), for: .touchUpInside)
          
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
        guard let locationData = self.locationVm?.getLoccationData,
        locationData.count > indexPath.section else { return }
        let location = locationData[indexPath.section]
        let allLocations = location.locations.flatMap { $0.value }
        guard indexPath.row < allLocations.count, let locationID = allLocations[indexPath.row].id else { return }
        let defaultId = String(allLocations[indexPath.row].id ?? 0)
        let user_loc_TypeID = String(allLocations[indexPath.row].userLOCTypeID ?? 0)
        self.locationVm?.makeDefaultAddressApi(id: defaultId, user_loc_type_id: user_loc_TypeID, is_default: "1")

    }
    

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
    let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "YourLocationEditView") as? YourLocationEditView
    guard let locationData = self.locationVm?.getLoccationData,
           locationData.count > section else { return nil }
           let location = locationData[section]
           let locationTypeNames = location.locations.keys.joined(separator: ", ")
           header?.titleLbl.text = locationTypeNames
           header?.section = section
           header?.delegate = self
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 60
    }
}
extension YourLocationEditVC:YourLocationEditViewDelegate{
    func addButtonTapped(in section: Int) {
         print("Add button tapped in section \(section)")
         let vc =  EditLocationVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
        }
}



extension YourLocationEditVC:LocationProtocol{
    func deleteAddressSucess() {
        self.locationVm?.getLocationTypeApi()
    }
    
    func makeAddressDefaultSuccess() {
        self.locationVm?.getLocationTypeApi()
    }
    
    func addOtherLocationSuccess() {
        ""
    }
    
    func getLocationTypeSuccess() {
        self.locationVm?.getLoccationData
        self.loctEditTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    func addUserLocationSpecificTypeSuccess() {
        ""
    }
}

//
//  ProfileVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit

class ProfileVC: UIViewController {

    @IBOutlet weak var lblUserName: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var lblMail: UILabel!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var tableViewHeight: NSLayoutConstraint!
    
    
    var profileVm:ProfileVM?
    var lblArray = ["Change Password", "About", "Terms & Conditions", "Privacy Policy", "Delete Account", "Log Out"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        self.registerTableView()
        self.profileVm = ProfileVM(observer: self)
        self.profileSuccess()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.profileVm?.profileApi()

    }
    func registerTableView(){
        self.tableview.delegate = self
        self.tableview.dataSource = self
        self.tableview.register(UINib(nibName: "ProfileTVC", bundle: nil), forCellReuseIdentifier: "ProfileTVC")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

    }
    
    
    @IBAction func btnEditProfileAction(_ sender: Any) {
        let vc = EditProfileVC()
        vc.editProfile = DataManager.getUserData ?? LoginData()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }

}


extension ProfileVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.lblArray.count
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        DispatchQueue.main.async {
            self.tableViewHeight.constant = self.tableview.contentSize.height
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTVC", for: indexPath) as! ProfileTVC
        cell.lblProfileSetting.text = self.lblArray[indexPath.row]
        cell.imgProfileSetting.image = UIImage(named: self.lblArray[indexPath.row])
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch self.lblArray[indexPath.row] {
        case "Change Password":
            let vc = ChangePasswordVC()
            self.navigationController?.pushViewController(vc, animated: true)
        case "About","Terms & Conditions","Privacy Policy":
            return
        case "Delete Account":
            let vc = DeleteAccountVC()
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true, completion: nil)
        case "Log Out":
            let vc = LogoutVC()
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true, completion: nil)
            return
        default:
            return
        }
    }
}

extension ProfileVC:ProfileProtocol{
    func profileSuccess() {
        let dict = DataManager.getUserData
        if dict?.signupType != 0{
            self.lblArray =  ["About", "Terms & Conditions", "Privacy Policy", "Delete Account", "Log Out"]
        }
        else{
            self.lblArray = ["Change Password", "About", "Terms & Conditions", "Privacy Policy", "Delete Account", "Log Out"]
        }
        self.lblUserName.text = "\(dict?.firstName ?? "") \(dict?.lastName ?? "")"
        self.lblMail.text = dict?.email ?? ""
        self.userImage.sd_setImage(with: URL(string: dict?.profileImage ?? ""),placeholderImage: UIImage(named: "profile"))
        self.tableview.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

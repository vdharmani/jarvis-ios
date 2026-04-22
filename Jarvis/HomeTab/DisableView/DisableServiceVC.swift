//
//  DisableServiceVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/01/25.
//

import UIKit

class DisableServiceVC: UIViewController {
    

    //MARK: - LifeCycle Methods -----
    override func viewDidLoad() {
        super.viewDidLoad()

       
    }
    
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

    }
    
    
    //MARK: - Button Actions----
   @IBAction func btnBackAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnCancelAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveAction(_ sender: Any) {
        checkMusicConnected()
        self.navigationController?.popViewController(animated: true)
    }
    
    func checkMusicConnected() {
        let homeModel = HomeModel()
        UserApiModel().ItunesConnectApi(isConnected:0,model: homeModel) { response, error in
            //SVProgressHUD.dismiss()
            if let jsonResponse = response{
                if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                    let userModel = try? JSONDecoder().decode(LoginModel.self, from: parsedData)
                    if userModel?.code == 200 {
                        //self.observer?.deleteSuccess()
                        NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                    }else if userModel?.code == 403 || userModel?.code == 401{
                        //self.observer?.tokenNil()
                    }else{
                        NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                    }
                }
            }
        }
    }
}

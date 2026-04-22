//
//  FitnessVM.swift
//  Jarvis
//
//  Created by dharmani on 29/01/26.
//

import SVProgressHUD

class FitnessVM{
    weak var delagate:FitnessProtocal?
    var fitnessTrackerList: [FitnessTrackerData]?

    init(delagate: FitnessProtocal? = nil) {
        self.delagate = delagate
    }
    
    func setFitnessGoals(dict:FitnessModel){
        FitnessService.setFitnessGoal(params: dict.convertToDict).uploadRequest(t: String.self,showloader: true, result: { result in
            switch result {
            case .success:
                self.delagate?.setGoalsSuccessfully()
                break
            case .failure:
                break
            }
        })
    }
    
    func updateCurrentFitnessStatus(dict:FitnessModel){
        FitnessService.setCurrentFitnessValue(params: dict.convertToDict).uploadRequest(t: String.self,showloader: false, result: { result in
            switch result {
            case .success:
                self.delagate?.setGoalsSuccessfully()
                break
            case .failure:
                break
            }
        })
    }
    
    func getUSerFitnessHomeApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    SVProgressHUD.show()
                    let finalUrl = (Constant.baseUrl + ApiName.getUserFitnessHome)
                    UserApiModel().getUserFitnessHome(model: SignupModel(), urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let parsedData = try? JSONSerialization.data(withJSONObject: response, options: .prettyPrinted){
                            let userDict = try? JSONDecoder().decode(FitnessTrackerModel.self, from: parsedData)
                            if userDict?.code == 200 {
                                self.fitnessTrackerList = userDict?.data ?? []
                                self.delagate?.getFitnessDataSuccessfully()
                            }else if userDict?.code == 401 || userDict?.code == 403{
                                
                            }else{
                                NotificationAlert.notificationAlert(titles: userDict?.message ?? "")
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    //MARK: setCurrentValueForGoalByType API---------------------------
    func setCurrentValueForGoalByTypeApi(type:String,value:String,epoch_Time:String,date:String,type_Id:String){
        var signModel = SignupModel()
        signModel.type = type
        signModel.value = value
        signModel.date = date
        signModel.epoch_time = epoch_Time
        signModel.type_id = type_Id
        let metadataDict: [String: Any] = [
            "bpm_min": "0",
            "bpm_max": "0"
        ]
        if let jsonData = try? JSONSerialization.data(withJSONObject: metadataDict, options: []),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            signModel.metadata = jsonString
        }
        UserApiModel().setCurrentValueForGoalByTypeApi(model: signModel) { response, error in
            
        }
    }
}

//
//  SelectLanguageVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD


protocol SelectLanguageProtocol {
    func getLanguageSuccess()
    func selecttLanguageSuccess()

    func tokenNil()
}
class SelectLanguageVM{
    var observer:SelectLanguageProtocol?
    var supportLang :[Lang]?
    var otherLangs :[Lang]?
    init(observer: SelectLanguageProtocol? = nil) {
        self.observer = observer
    }
    
    //MARK: getLanguagesToTalkWithJarvisApi--------------------
    
    func getLanguagesToTalkWithJarvisAPI(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalURL =  Constant.baseUrl + ApiName.getLanguagesToTalkWithJarvis
                    UserApiModel().getLanguageToTalktoJArvisApi(model: signModel, urls: finalURL) { response, error in
                    SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                do {
                                    let userDict = try JSONDecoder().decode(SelectLanguageModel.self, from: parsedData ?? Data())
                                    let gg = userDict.code ?? 0
                                    print(gg, "✅ Decoded successfully")
                                    if userDict.code == 200 {
                                       let hh = userDict.data ?? SelectLanguageData()
                                        self.supportLang = hh.supportedLangs ?? [Lang]()
                                        self.otherLangs = hh.otherLangs ?? [Lang]()
                                        self.observer?.getLanguageSuccess()
                                    }else if userDict.code == 401 || userDict.code == 403 {
                                        self.observer?.tokenNil()
                                    }else {
                                        NotificationAlert.notificationAlert(titles: userDict.message ?? "")
                                    }

                                } catch {
                                    print("❌ JSON Decoding failed:", error)
                                }

                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                }
            }
        }
    }
    
    //MARK: SELECT LANG API-----------------
    
    func selectLanguageApi(id:String){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    var signModel = SignupModel()
                    signModel.language_id = id
                    UserApiModel().selectLanguageAPI(model: signModel) { response, error in
                        if let jsonResponse = response{
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                do {
                                    let userDict = try JSONDecoder().decode(SelectLangModel.self, from: parsedData ?? Data())
                                    let gg = userDict.code ?? 0
                                    print(gg, "✅ Decoded successfully")
                                    if userDict.code == 200 {
                                        let hh = userDict.data ?? SelectLangData()
                                        self.observer?.selecttLanguageSuccess()
                                    }else if userDict.code == 401 || userDict.code == 403 {
                                        self.observer?.tokenNil()
                                    }else {
                                        NotificationAlert.notificationAlert(titles: userDict.message ?? "")
                                    }
                                } catch {
                                    print("❌ JSON Decoding failed:", error)
                                }
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)

                }
            }
                }

    }
}

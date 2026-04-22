//
//  SelectLanguageVC.swift
//  Jarvis
//
//  Created by dr mac on 01/02/25.
//

import UIKit

class SelectLanguageVC: UIViewController {

    @IBOutlet weak var selectTableView: UITableView!
    var selectedIndex: IndexPath? = nil
    var supportlanguageArry = [("English","India"),("Spanish","Spain"),("हिन्दी","भारत")]
    var otherlanguageArry = [("English","Australia"),("English","United States"),("English","United Kingdom")]
    var selectLangVm : SelectLanguageVM?

    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        registerTableHeaderFooterView()
        selectTableView.allowsSelection = true
        self.selectLangVm = SelectLanguageVM(observer: self)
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
    

    func setup(){
        selectTableView.delegate = self
        selectTableView.dataSource = self
        selectTableView.register(UINib(nibName: "selectLanguageCell", bundle: nil), forCellReuseIdentifier: "selectLanguageCell")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.selectLangVm?.getLanguagesToTalkWithJarvisAPI()
    }
    func registerTableHeaderFooterView(){
        self.selectTableView.register(UINib(nibName: "LanguageViewHeader", bundle: nil), forHeaderFooterViewReuseIdentifier: "LanguageViewHeader")
    }
    
    @IBAction func btnContinue(_ sender: Any) {
        let vc = JarvisSpeakVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
   
}
extension SelectLanguageVC:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return  self.selectLangVm?.supportLang?.count ?? 0
        }else{
            return self.selectLangVm?.otherLangs?.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "selectLanguageCell", for: indexPath) as! selectLanguageCell

        let language = indexPath.section == 0 ? self.selectLangVm?.supportLang?[indexPath.row] : self.selectLangVm?.otherLangs?[indexPath.row]
        
        cell.languageLbl.text = language?.name
        cell.countryLbl.text = language?.country
        if language?.isSelected == 1 {
               cell.tickImg.isHidden = false
           } else {
               cell.tickImg.isHidden = true
           }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         return 75
    }
    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let previousIndex = selectedIndex
//        if selectedIndex == indexPath {
//            selectedIndex = nil
//        } else {
//            selectedIndex = indexPath
//        }
//        var indexPathsToReload = [indexPath]
//        if let previous = previousIndex {
//            indexPathsToReload.append(previous)
//        }
//        selectTableView.reloadData()
//    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            guard var language = self.selectLangVm?.supportLang?[indexPath.row] else { return }

//            // Toggle isSelected
//            language.isSelected = (language.isSelected == 1) ? 0 : 1
//            self.selectLangVm?.supportLang?[indexPath.row] = language
            self.selectLangVm?.selectLanguageApi(id: String(language.id ?? 0))

        } else {
//            guard var language = self.selectLangVm?.otherLangs?[indexPath.row] else { return }
//
//            // Toggle isSelected
//            language.isSelected = (language.isSelected == 1) ? 0 : 1
//            self.selectLangVm?.otherLangs?[indexPath.row] = language
//            self.selectLangVm?.selectLanguageApi(id: String(language.id ?? 0))
        }

        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "LanguageViewHeader") as? LanguageViewHeader
        header?.titleLbll.text = section == 0 ? "SUPPORTED LANGUAGES" : "OTHER LANGUAGES"
        header?.detailView.isHidden = section == 0 ? true:false
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0{
            return 36
        }else{
            return 115
        }
       
    }
    
}


//MARK:  LanguageProtocol ----------
extension SelectLanguageVC:SelectLanguageProtocol{
    
    
    func selecttLanguageSuccess() {
        self.selectLangVm?.getLanguagesToTalkWithJarvisAPI()
    }
    
    func getLanguageSuccess() {
        self.selectLangVm?.supportLang
        self.selectLangVm?.otherLangs
        self.selectTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()

    }
    
    
}

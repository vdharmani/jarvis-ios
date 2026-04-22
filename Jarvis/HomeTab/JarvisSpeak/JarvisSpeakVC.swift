//
//  JarvisSpeakVC.swift
//  Jarvis
//
//  Created by dr mac on 03/02/25.
//

import UIKit

class JarvisSpeakVC: UIViewController {
   
    

    @IBOutlet weak var speakText: UITextView!
    @IBOutlet weak var jarvisTableView: UITableView!
    var rightArray = ["Can you recommend a good movie to watch tonight","Sure! What genre are you in the mood for? Action, comedy, drama?","I’m thinking something sci-fi with a good storyline.","How about Interstellar? It’s a great sci-fi movie with stunning visuals and an emotional storyline. Perfect for a thought-provoking evening!","Sounds perfect, I’ll watch that. Thanks!"]
    override func viewDidLoad() {
        super.viewDidLoad()
        setUp()
    }

    func setUp(){
        jarvisTableView.delegate = self
        jarvisTableView.dataSource = self
        jarvisTableView.register(UINib(nibName: "RightTableCell", bundle: nil), forCellReuseIdentifier: "RightTableCell")
        jarvisTableView.register(UINib(nibName: "LeftTableCell", bundle: nil), forCellReuseIdentifier: "LeftTableCell")
       
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
//    func didDetectJarvisCommand(_ command: String) {
//        print("🎤 Voice command received: \(command)")
//
//        DispatchQueue.main.async {
//            guard let topVC = UIApplication.topViewController() else { return }
//
//            let nav = topVC.navigationController ?? topVC
//
//            var vcToPush: UIViewController?
//
//            switch command {
//            case "profile":
//                vcToPush = ProfileVC()
//            case "settings":
//                vcToPush = PrivacySettingVC()
//            case "language":
//                vcToPush = SelectLanguageVC()
//            case "music":
//                vcToPush = MusicMoreVC()
//            case "tasks":
//                vcToPush = TodayTaskVC()
//            case "reminders":
//                vcToPush = ReminderListVC()
//            case "events":
//                vcToPush = EventsListVC()
//            case "fitness":
//                vcToPush = FitnessTrackerVC()
//            default:
//                print("⚠️ Unknown command: \(command)")
//            }
//
//            guard let vc = vcToPush else { return }
//
//            // ✅ Always push fresh controller
//            if let navigationController = topVC.navigationController {
//                navigationController.pushViewController(vc, animated: true)
//            } else {
//                topVC.present(vc, animated: true)
//            }
//        }
//    }

    

    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    @IBAction func btnSpeak(_ sender: Any) {
    }
}

extension JarvisSpeakVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rightArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row % 2 == 0 { // Even index - Right side
                   let cell = tableView.dequeueReusableCell(withIdentifier: "RightTableCell", for: indexPath) as! RightTableCell
                    cell.rightMsgLbl.text = rightArray[indexPath.row]
                   return cell
               } else { // Odd index - Left side
                   let cell = tableView.dequeueReusableCell(withIdentifier: "LeftTableCell", for: indexPath) as! LeftTableCell
                   cell.leftmsgLbl.text = rightArray[indexPath.row]
                   return cell
               }    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
}

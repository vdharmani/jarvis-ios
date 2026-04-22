//
//  EditLocationVC.swift
//  Jarvis
//
//  Created by dr mac on 03/02/25.
//

import UIKit

class EditLocationVC: UIViewController {

    @IBOutlet weak var nameText: UITextField!
    @IBOutlet weak var editText: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tabBarController?.tabBar.isHidden = false
//        JarvisVoiceManager.shared.delegate = self
//        JarvisVoiceManager.shared.requestPermissions { granted in
//        if granted {
//        JarvisVoiceManager.shared.startListening()
//                 } else {
//        print("Mic or speech permission denied.")
//                 }
//             }
    }

    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnCross(_ sender: Any) {
    }
    
    @IBAction func btnSAve(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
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

}

//
//  Alert_DeleteVC.swift
//  Jarvis
//
//  Created by Deepanshi Verma on 12/08/25.
//

import UIKit

class Alert_DeleteVC: UIViewController {

    @IBOutlet weak var YesBtn: UIButton!
    @IBOutlet weak var NoBtn: UIButton!
    @IBOutlet weak var AreYouSureLabel: UILabel!
    @IBOutlet weak var DeleteTaskLabel: UILabel!
    @IBOutlet weak var imageVw: UIImageView!
    var taskId: Int?
    var onDeleteSuccess: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()

   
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


    @IBAction func actionNo(_ sender: Any) {
        dismiss(animated: true)
    }
    
    @IBAction func actionYes(_ sender: Any) {
        guard let taskId = taskId else { return }

               // Example: Call API to delete
               deleteTask(with: taskId) { [weak self] success in
                   if success {
                       DispatchQueue.main.async {
                           self?.dismiss(animated: true) {
                               self?.onDeleteSuccess?() // notify previous VC
                           }
                       }
                   } else {
                       // Show error alert if needed
                   }
               }
    }
    
    private func deleteTask(with id: Int, completion: @escaping (Bool) -> Void) {
           let url = "https://yourapi.com/deleteTask/\(id)"
           let params: [String: Any] = ["id": id]

//           AFWrapperClass.shared.callPostMethod(url: url, parameters: params) { response, error in
//               if let error = error {
//                   print("Error deleting task:", error)
//                   completion(false)
//               } else {
//                   completion(true)
//               }
//           }
       }
    
}

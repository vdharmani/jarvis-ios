//
//  FitnessEnableVC.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit

class FitnessEnableVC: UIViewController {

    @IBOutlet weak var upView: UIView!
    @IBOutlet weak var seeMoreLbl: UILabel!
    @IBOutlet weak var btnSeeeMoreImg: UIImageView!
    @IBOutlet weak var downView: UIView!
    @IBOutlet weak var seeLess: UILabel!
    @IBOutlet weak var btnSeeeLessImg: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()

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
    

    @IBAction func btnDownAction(_ sender: Any) {
        downView.isHidden = true
        upView.isHidden = false
        seeMoreLbl.isHidden = false
        btnSeeeMoreImg.isHidden = false
        seeLess.isHidden = true
        btnSeeeLessImg.isHidden = true
    }
    @IBAction func btnUpAction(_ sender: Any) {
        downView.isHidden = false
        upView.isHidden = true
        seeMoreLbl.isHidden = true
        btnSeeeMoreImg.isHidden = true
        seeLess.isHidden = false
        btnSeeeLessImg.isHidden = false
    }
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnEnableAction(_ sender: Any) {
        let vc = FitnessLinkedVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func jbtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnLink(_ sender: Any) {
        let vc = FitnessDisableServiceVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

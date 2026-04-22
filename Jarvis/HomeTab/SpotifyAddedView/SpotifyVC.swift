//
//  SpotifyVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit


class SpotifyVC: UIViewController {

    @IBOutlet weak var headerTopItunesLabel: UILabel!
    @IBOutlet weak var upView: UIView!
    @IBOutlet weak var seeLess: UILabel!
    @IBOutlet weak var seeMoreLbl: UILabel!
    @IBOutlet weak var downView: UIView!
    @IBOutlet weak var btnSeee: UIButton!
    @IBOutlet weak var btnSeeeMoreImg: UIImageView!
    @IBOutlet weak var btnSeeeLessImg: UIImageView!
    @IBOutlet weak var viewHeight: NSLayoutConstraint!
    var onSaveSpotify: ((String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
        self.downView.isHidden = true
        self.headerTopItunesLabel.font = UIFont(name: "Nunito-ExtraBold", size: 15)
    }
    
    @IBAction func btnEnableAction(_ sender: Any) {
        self.onSaveSpotify?("Text")

    }
    
    @IBAction func btnLink(_ sender: Any) {
        let vc = SpotifyDisableService()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func jbtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnUpAction(_ sender: Any){
        downView.isHidden = false
        upView.isHidden = true
        seeMoreLbl.isHidden = true
        btnSeeeMoreImg.isHidden = true
        seeLess.isHidden = false
        btnSeeeLessImg.isHidden = false
    }
    
    @IBAction func btnDownAction(_ sender: Any){
        downView.isHidden = true
        upView.isHidden = false
        seeMoreLbl.isHidden = false
        btnSeeeMoreImg.isHidden = false
        seeLess.isHidden = true
        btnSeeeLessImg.isHidden = true
    }
    
    @IBAction func btnUpAndDownAction(_ sender: Any) {
    }
}


extension UIApplication {
    class func getTopViewController(base: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return getTopViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController {
            return getTopViewController(base: tab.selectedViewController)
        }
        if let presented = base?.presentedViewController {
            return getTopViewController(base: presented)
        }
        return base
    }
}

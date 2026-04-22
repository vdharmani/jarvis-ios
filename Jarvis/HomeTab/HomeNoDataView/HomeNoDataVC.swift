//
//  HomeNoDataVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit


class HomeNoDataVC: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        
    }

    @IBAction func btnNotification(_ sender: Any) {
        let vc = NotificationsVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func btnMusicAction(_ sender: Any) {
        let vc = SpotifyVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnDevicesAction(_ sender: Any) {
        let vc = MusicMoreVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTasksAction(_ sender: Any) {
        let vc = AddTaskVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    
    @IBAction func btnReminderAction(_ sender: Any) {
        let vc = AddRemainderVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)    }
    
    
    @IBAction func btnFitnessTrackerAction(_ sender: Any) {
        let vc = FitnessTrackerVC()
        self.navigationController?.navigationBar.isHidden = true

//        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnEventsAction(_ sender: Any) {
        let vc = HomeVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnWeather(_ sender: Any) {
        let vc = WeatherVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

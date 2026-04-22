//
//  LinkedServicesVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit
import SpotifyiOS

class LinkedServicesVC: UIViewController{
    @IBOutlet weak var linkServiceTableView: UITableView!
    var linkArray = ["Linked Services","Link More Services"]

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
    }
    
    func setUp(){
        self.linkServiceTableView.delegate = self
        self.linkServiceTableView.dataSource = self
        self.linkServiceTableView.register(UINib(nibName: "LinkServiceTableViewCell", bundle: nil), forCellReuseIdentifier: "LinkServiceTableViewCell")
        self.linkServiceTableView.register(UINib(nibName: "LinkHeaderView", bundle: nil), forHeaderFooterViewReuseIdentifier: "LinkHeaderView")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
    }
    

    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func jBtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
         vc.hidesBottomBarWhenPushed = true
         self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension LinkedServicesVC:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return linkArray.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LinkServiceTableViewCell", for: indexPath) as! LinkServiceTableViewCell
        if indexPath.section == 0 {
            cell.linkImage.image = UIImage(named: "linkkSpotify")
            cell.titleLbl.text = "Spotify"
        }else if indexPath.section == 1 {
            cell.linkImage.image = UIImage(named: "appleHealth")
            cell.titleLbl.text = "Apple Health"
        }
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         return 65
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "LinkHeaderView") as? LinkHeaderView
        header?.titleLbl.text = linkArray[section]
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {        }
    }
}


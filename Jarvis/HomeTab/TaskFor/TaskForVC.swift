//
//  TaskForVC.swift
//  Jarvis
//
//  Created by dr mac on 30/01/25.
//

import UIKit

class TaskForVC: UIViewController {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var hashLbl: UILabel!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var heightConstant: NSLayoutConstraint!
    @IBOutlet weak var taskTableView: UITableView!
    var selectedDataCallback: ((String,String) -> Void)?
    var selectedData = String()
    var selectedDataId = String()
    var taskForVm:TaskForVM?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
        self.taskForVm = TaskForVM(observer: self)
//        JarvisVoiceManager.shared.delegate = self
//        JarvisVoiceManager.shared.requestPermissions { granted in
//        if granted {
//        JarvisVoiceManager.shared.startListening()
//                 } else {
//        print("Mic or speech permission denied.")
//                 }
//             }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.taskForVm?.taskForListApi()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    

    
    func setUp(){
        self.taskTableView.delegate = self
        self.taskTableView.dataSource = self
        self.taskTableView.register(UINib(nibName: "RepeatTableCell", bundle: nil), forCellReuseIdentifier: "RepeatTableCell")
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(labelTapped))
        let tapGesturesss = UITapGestureRecognizer(target: self, action: #selector(labelTapped))
        let tapGestures = UITapGestureRecognizer(target: self, action: #selector(labelTapped))
        self.topView.isUserInteractionEnabled = true
        self.topView.addGestureRecognizer(tapGesturesss)
        self.hashLbl.isUserInteractionEnabled = true
        self.hashLbl.addGestureRecognizer(tapGesture)
    }
    
    
    @objc func labelTapped() {
        self.dismiss(animated: true, completion: nil)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.applyTopCornerRadius(view: mainView, radius: 20)
    }
    func updateTableViewHeight() {
        self.heightConstant.constant = taskTableView.contentSize.height
        view.layoutIfNeeded()
    }
    
    func applyTopCornerRadius(view: UIView, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: view.bounds,
                                byRoundingCorners: [.topLeft, .topRight],
                                cornerRadii: CGSize(width: radius, height: radius))
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        view.layer.mask = maskLayer
    }
    
}

extension TaskForVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.taskForVm?.taskList.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RepeatTableCell", for: indexPath) as! RepeatTableCell
        let dict = self.taskForVm?.taskList[indexPath.row]
        
        cell.topView.backgroundColor = #colorLiteral(red: 0.1510033607, green: 0.1772026718, blue: 0.1967980564, alpha: 1)
        cell.dashLbl.isHidden = true
        cell.repeatLbl.text = "\(dict?.firstName ?? "") \(dict?.lastName ?? "")"
        
        // Show tick only if this row matches the selectedDataId
        if String(dict?.id ?? 0) == self.selectedDataId {
            cell.tickImage.isHidden = false
        } else {
            cell.tickImage.isHidden = true
        }
        
        return cell
    }

    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let dict = self.taskForVm?.taskList[indexPath.row]
        self.selectedData = "\(dict?.firstName ?? "") \(dict?.lastName ?? "")"
        self.selectedDataId = String(dict?.id ?? 0)
        self.taskTableView.reloadData()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.dismiss(animated: true) {
                self.selectedDataCallback?(self.selectedData,self.selectedDataId)
            }
        }
    }
}

extension TaskForVC:TaskForProtocol{
    func updateTaskForSuccess() {
        self.taskTableView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
    
    
}

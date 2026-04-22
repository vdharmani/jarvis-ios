//
//  FitnessTrackerVC.swift
//  Jarvis
//
//  Created by dr mac on 24/01/25.
//

import UIKit
import HealthKit

class FitnessTrackerVC: UIViewController {
    @IBOutlet weak var fitnessCollectionView: UICollectionView!
    var stepsTrackerVM:StepsTrackerVM?
    var fitnessTrackerArray: [FitnessTrackerData]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
        self.stepsTrackerVM = StepsTrackerVM(observer: self)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        HealthKitManager.shared.updateData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.stepsTrackerVM?.getUSerFitnessHomeApi()
    }
    
    func updateUI() {
        self.fitnessCollectionView.reloadData()
    }
    
    //MARK: Updates UI
    func setUp(){
        self.fitnessCollectionView.delegate = self
        self.fitnessCollectionView.dataSource = self
        self.fitnessCollectionView.register(UINib(nibName: "FitnessTrackerCollectionCell", bundle: nil), forCellWithReuseIdentifier: "FitnessTrackerCollectionCell")
        self.navigationController?.isNavigationBarHidden = true
        self.navigationController?.navigationBar.isHidden = true
    }
    
    @IBAction func btnBAck(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

//MARK: Collection View Calling
extension FitnessTrackerVC : UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return fitnessTrackerArray?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FitnessTrackerCollectionCell", for: indexPath) as! FitnessTrackerCollectionCell
        let dict = fitnessTrackerArray?[indexPath.row].goal
        if indexPath.row == 0 {
            cell.titleLbl.text = (self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "0")
            cell.detailLbl.text = "Daily goal \(dict?.targetValue ?? "0")"
            cell.mainImage.image = UIImage(named: "goal")
        }
        else if indexPath.row == 1 {
            let mlString = self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "0"          // e.g., "2500 ml"
            cell.titleLbl.text = "\(mlString)"
            cell.detailLbl.text = "Daily goal \(dict?.targetValue ?? "0") mL"
            cell.mainImage.image = UIImage(named: "glass")
        }
        else if indexPath.row == 2 {
            cell.titleLbl.text = "\(self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "0") cal"
            cell.detailLbl.text = "Daily eat upto \(dict?.targetValue ?? "0") cal"
            cell.mainImage.image = UIImage(named: "cal")
        }
        else if indexPath.row == 3 {
            cell.titleLbl.text = "\(self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "") kg"
            cell.detailLbl.text = "Weight goal \(dict?.targetValue ?? "0") kg"
            cell.mainImage.image = UIImage(named: "kg")
        }
        else if indexPath.row == 4 {
            cell.titleLbl.text = self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "0"
            cell.detailLbl.text = "BPM"
            cell.mainImage.image = UIImage(named: "bpm")
        }
        else {
            cell.titleLbl.text = self.fitnessTrackerArray?[indexPath.row].currentValue?.value ?? "0"
            let hourText = (Int(dict?.targetValue ?? "0") ?? 0) > 1 ? "hours" : "hour"

            cell.detailLbl.text = "Sleep goal \(dict?.targetValue ?? "0") \(hourText)"
            cell.mainImage.image = UIImage(named: "hours")
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.width) / 2 - 5, height: 210)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            let vc = StepsTrackerVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }else if indexPath.row == 1 {
            let vc = WaterInTakeVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }else if indexPath.row == 2 {
            let vc = CaloriesTakeVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }else if indexPath.row == 3 {
            let vc = WeightInTakeVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }else if indexPath.row == 4{
            let vc = HeartIntakeVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }else if indexPath.row == 5 {
            let vc = SleepInTakeVC()
            vc.stepsData = self.fitnessTrackerArray?[indexPath.row]
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//MARK: StepsTrackerProtocol
extension FitnessTrackerVC:StepsTrackerProtocol{
    func setCurrentValueForGoalByTypeSuccess() {
        print("setCurrentValueForGoalByTypeSuccess")
        
    }
    
    func getFitnessDataByFitnessSuccess() {
        print("getFitnessDataByFitnessSuccess")
    }
    
    func StepsTrackerSuccess() {
        print("StepsTrackerSuccess")
    }
    
    func fitnessHomeDataSuccess() {
        self.fitnessTrackerArray = self.stepsTrackerVM?.fitnessTrackerList
        print("Fetched fitnessTrackerArray count: \(self.fitnessTrackerArray?.count ?? 0)")
        for (index, item) in (fitnessTrackerArray ?? []).enumerated() {
            print("Item \(index): goal = \(item.goal?.targetValue ?? "nil")")
        }
        self.fitnessCollectionView.reloadData()
        print("fitnessHomeDataSuccess")
    }
    
    func fitnessFilterGraphDaySuccess() {
        print("fitnessFilterGraphDaySuccess")
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

//
//  WeatherVC.swift
//  Jarvis
//
//  Created by dr mac on 24/01/25.
//

import UIKit
import WeatherKit
import CoreLocation
import CloudKit

class WeatherVC: UIViewController {
    @IBOutlet weak var weeklyTableView: UITableView!
    @IBOutlet weak var weatherCollectionView: UICollectionView!
    @IBOutlet weak var todayLbl: UILabel!
    @IBOutlet weak var humidityLbl: UILabel!
    @IBOutlet weak var uvLbl: UILabel!
    @IBOutlet weak var windLbl: UILabel!
    @IBOutlet weak var pressureLbl: UILabel!
    @IBOutlet weak var weatherImg: UIImageView!
    @IBOutlet weak var weaterLbl: UILabel!
    @IBOutlet weak var tempLbl: UILabel!
    @IBOutlet weak var cityLbl: UILabel!
    @IBOutlet weak var daysConstraint: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setup()
        self.weaterLbl.textColor = #colorLiteral(red: 0.8569224477, green: 0.8521482348, blue: 0.8558059335, alpha: 1)
        self.todayLbl.text = DateFormatter.localizedString(from: Date(), dateStyle: .full, timeStyle: .none)
        self.weatherImg.tintColor = .white
        WeatherManager.shared.getLocation()
        self.updateWeatherDetials()
        NotificationCenter.default.addObserver(self, selector: #selector(self.weatherUpdated), name: .weatherUpdated, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func setup(){
        self.weeklyTableView.delegate = self
        self.weeklyTableView.dataSource = self
        self.weeklyTableView.register(UINib(nibName: "WeatherTableViewCell", bundle: nil), forCellReuseIdentifier: "WeatherTableViewCell")
        self.weatherCollectionView.delegate = self
        self.weatherCollectionView.dataSource = self
        self.weatherCollectionView.register(UINib(nibName: "WeatherCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "WeatherCollectionViewCell")
    }
    
    @objc func weatherUpdated(){
        self.updateWeatherDetials()
    }
    
    func updateWeatherDetials(){
        DispatchQueue.main.async {
            self.humidityLbl.text = WeatherManager.shared.humidity
            self.uvLbl.text = WeatherManager.shared.UV
            self.windLbl.text = WeatherManager.shared.wind
            self.pressureLbl.text = WeatherManager.shared.pressure
            self.weatherImg.image = UIImage(systemName:  WeatherManager.shared.systemImageName)
            self.weaterLbl.text = WeatherManager.shared.weater
            self.tempLbl.text = WeatherManager.shared.temperature
            self.cityLbl.text = WeatherManager.shared.cityName
            self.weatherCollectionView.reloadData()
            self.weeklyTableView.reloadData()
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}


extension WeatherVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return WeatherManager.shared.weeklyReport.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "WeatherTableViewCell", for: indexPath) as! WeatherTableViewCell
        let day = WeatherManager.shared.weeklyReport[indexPath.row]
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        cell.dayLbl.text = formatter.string(from: day.date)
        cell.maxTempLbl.text = "\(Int(day.highTemperature.value))°"
        cell.minTempLbl.text = "\(Int(day.lowTemperature.value))°"
        if let image = UIImage(systemName: day.symbolName) {
            cell.weatherImg.image = image
            cell.weatherImg.tintColor = .white
        } else {
            cell.weatherImg.image = UIImage(systemName: "cloud")
            cell.weatherImg.tintColor = .white
        }
        self.daysConstraint.constant = tableView.contentSize.height
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 55
    }
}


extension WeatherVC :UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return WeatherManager.shared.todayArray.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WeatherCollectionViewCell", for: indexPath) as! WeatherCollectionViewCell
        let hourData = WeatherManager.shared.todayArray[indexPath.item]
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        cell.timeLbl.text = formatter.string(from: hourData.date)
        cell.tempLbl.text = "\(Int(hourData.temperature.value))°"
        if let image = UIImage(systemName: hourData.symbolName) {
            cell.weatherImg.image = image
            cell.weatherImg.tintColor = .white
        }
        else {
            cell.weatherImg.image = UIImage(systemName: "cloud")
            cell.weatherImg.tintColor = .white
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width) / 5.5, height: 150)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
}

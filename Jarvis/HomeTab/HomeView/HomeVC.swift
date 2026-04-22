////
//  HomeVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/01/25.
//

import UIKit
import HomeKit
import CoreLocation


class HomeVC: UIViewController {
    @IBOutlet weak var addTaskBtn: UIButton!
    @IBOutlet weak var reminderBtn: UIButton!
    @IBOutlet weak var taskBtn: UIButton!
    @IBOutlet weak var eventsBtn: UIButton!
    @IBOutlet weak var fitnessBtn: UIButton!
    @IBOutlet weak var addEventsBtn: UIButton!
    @IBOutlet weak var addFitnessBtn: UIButton!
    @IBOutlet weak var addReminderBtn: UIButton!
    @IBOutlet weak var musicArrowBtn: UIButton!
    @IBOutlet weak var eventsArrowBtn: UIButton!
    @IBOutlet weak var taskArrowBtn: UIButton!
    @IBOutlet weak var reminderArrowBtn: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var collectionViewMusic: UICollectionView!
    @IBOutlet weak var tableViewTaskHeight: NSLayoutConstraint!
    @IBOutlet weak var tableViewTask: UITableView!
    @IBOutlet weak var tableViewRemainder: UITableView!
    @IBOutlet weak var tableViewRemainderHeight: NSLayoutConstraint!
    @IBOutlet weak var fitnessCollectionViewCell: UICollectionView!
    @IBOutlet weak var tableViewEvents: UITableView!
    @IBOutlet weak var tableViewEventHeight: NSLayoutConstraint!
    @IBOutlet weak var viewAllMusicBtn: UIButton!
    @IBOutlet weak var weatherCountry: UILabel!
    @IBOutlet weak var weatherCity: UILabel!
    @IBOutlet weak var weaterTempLbl: UILabel!
    @IBOutlet weak var weatherImg: UIImageView!
    @IBOutlet weak var linkSpotifyView: UIView!

    var pageNo = 1
    var perPage = 10
    var homeListArray:HomeData?
    var imgArray = ["foots","glass","cal","kg","bpm","hours"]
    var colr : [String] = ["color1" , "color2" , "color3" , "color4"]
    var homeVM:HomeVM?
    var fitnessTrackerArray: [FitnessTrackerData]?
    var homeManager:HMHomeManager?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.scrollView.isHidden = true
        self.registerCollectionView()
        self.registerTableView()
        NotificationCenter.default.addObserver(self, selector: #selector(self.hitApi), name: .listUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.handleMusicUpdate(_:)), name: .listUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateSpotifyTrackList), name: .spotifyTrackUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.weatherUpdated), name: .weatherUpdated, object: nil)
        self.tableViewEvents.addObserver(self,forKeyPath: "contentSize",options: .new,context: nil)
        self.tableViewTask.addObserver(self,forKeyPath: "contentSize",options: .new,context: nil)
        self.tableViewRemainder.addObserver(self,forKeyPath: "contentSize",options: .new,context: nil)
    }
    
    deinit {
        self.tableViewEvents.removeObserver(self, forKeyPath: "contentSize")
        self.tableViewTask.removeObserver(self, forKeyPath: "contentSize")
        self.tableViewRemainder.removeObserver(self, forKeyPath: "contentSize")
        NotificationCenter.default.removeObserver(self)
        NotificationCenter.default.removeObserver(self, name: .listUpdated, object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.checkSpotifyLinked()
        self.apiCall()
        SpotifyManager.shared.getSpotifyAPIAccess()
        WeatherManager.shared.getLocation()
        self.setWeatherDetails()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self,selector: #selector(refreshListFromSiri),name: .siriCommandDidSucceed,object: nil)
        HealthKitManager.shared.updateData()
        if (self.homeListArray?.music?.count ?? 0) > 0 {
            self.reloadUI()
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        NotificationCenter.default.removeObserver(self, name: .siriCommandDidSucceed, object: nil)
    }
    
    @objc func refreshListFromSiri() {
        print("Siri added an item. Refreshing UI...")
        self.apiCall()
    }
    
    func checkSpotifyLinked(){
        if SpotifyManager.shared.isSpotifyInstalled(){
            self.linkSpotifyView.isHidden = true
            self.viewAllMusicBtn.isHidden = false
            self.collectionViewMusic.isHidden = false
        }
        else{
            self.linkSpotifyView.isHidden = false
            self.viewAllMusicBtn.isHidden = true
            self.collectionViewMusic.isHidden = true
        }
    }
    
    @objc func weatherUpdated(){
        self.setWeatherDetails()
    }
    
    func setWeatherDetails(){
        DispatchQueue.main.async {
            self.weatherImg.image = UIImage(systemName:WeatherManager.shared.systemImageName)
            self.weatherImg.tintColor = .white
            self.weatherCity.text = WeatherManager.shared.cityName
            self.weaterTempLbl.text = WeatherManager.shared.temperature
            self.weatherCountry.text = WeatherManager.shared.countryName
        }
    }
    
    
    @objc func handleMusicUpdate(_ notification: Notification) {
        if let musicList = notification.object as? [MusicModel] {
            self.homeListArray?.music = musicList
            self.reloadUI()
        }
    }
    
    @objc func updateSpotifyTrackList(){
        DispatchQueue.main.async {
            self.collectionViewMusic.reloadData()
        }
    }
    
    @objc func hitApi() {
        self.homeVM?.homeApiCall(filter: "", search_query: "")
    }
    
    func apiCall(){
        self.homeVM = HomeVM(observer: self)
        self.homeVM?.homeApiCall(filter: "0", search_query: "")
    }
    
    func registerCollectionView(){
        self.collectionViewMusic.delegate = self
        self.collectionViewMusic.dataSource = self
        self.collectionViewMusic.register(UINib(nibName: "SongsCVC", bundle: nil), forCellWithReuseIdentifier: "SongsCVC")
        self.fitnessCollectionViewCell.delegate = self
        self.fitnessCollectionViewCell.dataSource = self
        self.fitnessCollectionViewCell.register(UINib(nibName: "FitnessCVC", bundle: nil), forCellWithReuseIdentifier: "FitnessCVC")
    }
    
    
    func registerTableView(){
        self.tableViewTask.delegate = self
        self.tableViewTask.dataSource = self
        self.tableViewTask.register(UINib(nibName: "TaskTVC", bundle: nil), forCellReuseIdentifier: "TaskTVC")
        
        self.tableViewRemainder.delegate = self
        self.tableViewRemainder.dataSource = self
        self.tableViewRemainder.register(UINib(nibName: "RemainderTVC", bundle: nil), forCellReuseIdentifier: "RemainderTVC")
        
        self.tableViewEvents.delegate = self
        self.tableViewEvents.dataSource = self
        self.tableViewEvents.register(UINib(nibName: "EventTVC", bundle: nil), forCellReuseIdentifier: "EventTVC")
    }
    
    
    @IBAction func btnNotification(_ sender: Any) {
        let vc = NotificationsVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }

    
    @IBAction func btnTaskList(_ sender: Any) {
        if (self.homeListArray?.tasks?.count ?? 0) > 0{
            let vc = TodayTaskVC()
            self.navigationController?.navigationBar.isHidden = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnReminderList(_ sender: Any) {
        if (self.homeListArray?.reminders?.count ?? 0) > 0{
            let vc = ReminderListVC()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnEventList(_ sender: Any) {
        if (self.homeListArray?.events?.count ?? 0) > 0{
            let vc = EventsListVC()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnWeather(_ sender: Any) {
        let vc = WeatherVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    
    //Mark:- ALL Btn Action
    @IBAction func btnEventsAction(_ sender: Any) {
        let vc = AllCalendarEventVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnMusicViewAll(_ sender: Any) {
        let vc = MusicMoreVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnFitnessAction(_ sender: Any) {
        let vc = FitnessTrackerVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func btnReminderAction(_ sender: Any) {
        let vc = AddRemainderVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnTaskAction(_ sender: Any) {
        let vc = AddTaskVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    //Mark:- 4 adds Btn Action
    @IBAction func btnAddTasks(_ sender: Any) {
        let vc = AddTaskVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnAddReminders(_ sender: Any) {
        let vc = AddRemainderVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnAddFitness(_ sender: Any) {
        let vc = FitnessTrackerVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnAddEvents(_ sender: Any) {
        let vc = AllCalendarEventVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnLinkSpotifyAction(_ sender: Any) {
        let appStoreURL = "https://apps.apple.com/in/app/spotify-music-and-podcasts/id324684580"
        
        if let url = URL(string: appStoreURL) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                print("Invalid URL or cannot open App Store")
            }
        }
    }
}

extension HomeVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == self.collectionViewMusic{
            return SpotifyManager.shared.spotifyTrackList.count
        }
        else{
            return self.homeListArray?.fitnessTracker?.count ?? 0
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == self.collectionViewMusic {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SongsCVC", for: indexPath) as! SongsCVC
            let dict = SpotifyManager.shared.spotifyTrackList[indexPath.row]
            
            cell.lblSinger.text = dict.artists?.first?.name ?? "No Name"
            cell.lblMusicName.text = dict.album?.name ?? "No Name"
            
            // Load image with SDWebImage
            if let imageUrl = dict.album?.images?.first?.url, let url = URL(string: imageUrl) {
                cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
            }
            else {
                cell.musicImage.image = UIImage(named: "placeholder")
            }
            return cell
        }
        else{
            let cell = self.fitnessCollectionViewCell.dequeueReusableCell(
                withReuseIdentifier: "FitnessCVC",
                for: indexPath
            ) as! FitnessCVC
            cell.titleLbl.text = ""
            cell.detailLbl.text = ""
            
            guard let tracker = homeListArray?.fitnessTracker,
                  tracker.indices.contains(indexPath.row) else {
                return cell
            }
            let data = tracker[indexPath.row]
            if indexPath.row == 0 {
                if HealthKitManager.shared.isStepCountAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.step)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                cell.detailLbl.text = "Daily goal \(data.goal?.targetValue ?? "0")"
            }
            else if indexPath.row == 1 {
                let goalWater = data.goal?.targetValue ?? "0"
                if HealthKitManager.shared.isDietaryWaterAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.waterIntake)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                cell.detailLbl.text = "Daily goal \(goalWater) mL"
                
            }
            else if indexPath.row == 2 {
                let goalCal = data.goal?.targetValue ?? "0"
                if HealthKitManager.shared.isDietaryEnergyConsumedAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.calorie)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                
                cell.detailLbl.text = "Daily eat upto \(goalCal) cal"
            }
            else if indexPath.row == 3 {
                let goalWeight = data.goal?.targetValue ?? "0"
                if HealthKitManager.shared.isBodyMassAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.weight)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                
                cell.detailLbl.text = "Weight goal \(goalWeight) kg"
                
            }
            else if indexPath.row == 4 {
                if HealthKitManager.shared.isHeartRateAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.BPM)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                cell.detailLbl.text = "BPM"
            }
            else {
                if HealthKitManager.shared.isSleepAnalysisAuthorized(){
                    cell.titleLbl.text = "\(HealthKitManager.shared.sleepHour)"
                }
                else{
                    cell.titleLbl.text = "\(data.currentValue?.value ?? "0")"
                }
                let hourText = (Int(data.goal?.targetValue ?? "0") ?? 0) > 1 ? "hours" : "hour"

                cell.detailLbl.text = "Sleep goal \(data.goal?.targetValue ?? "0") \(hourText)"
            }
            
            cell.fitnessImg.image = UIImage(named: imgArray[indexPath.row])
            return cell
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == self.collectionViewMusic{
            return CGSize(width: collectionView.frame.width/2.6, height: collectionView.frame.height)
        }
        else {
            return CGSize(width: collectionView.frame.width/2.6, height: collectionView.frame.height)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == self.collectionViewMusic {
            if let uri = SpotifyManager.shared.spotifyTrackList[indexPath.row].uri{
                SpotifyManager.shared.linkedSpotiy(uri: uri)
            }
        }
        if collectionView == fitnessCollectionViewCell{
            if indexPath.row == 0 {
                let vc = StepsTrackerVC()
                vc.stepsData = self.fitnessTrackerArray?[0]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }else if indexPath.row == 1 {
                let vc = WaterInTakeVC()
                vc.stepsData = self.fitnessTrackerArray?[1]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }else if indexPath.row == 2 {
                let vc = CaloriesTakeVC()
                vc.stepsData = self.fitnessTrackerArray?[2]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }else if indexPath.row == 3 {
                let vc = WeightInTakeVC()
                vc.stepsData = self.fitnessTrackerArray?[3]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }else if indexPath.row == 4{
                let vc = HeartIntakeVC()
                vc.stepsData = self.fitnessTrackerArray?[4]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }else if indexPath.row == 5 {
                let vc = SleepInTakeVC()
                vc.stepsData = self.fitnessTrackerArray?[5]
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
}


extension HomeVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == tableViewTask {
            return self.homeListArray?.tasks?.count ?? 0
        } else if tableView == tableViewRemainder {
            return self.homeListArray?.reminders?.count ?? 0
        } else if tableView == self.tableViewEvents {
            return self.homeListArray?.events?.count ?? 0
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.tableViewTask{
            let cell = self.tableViewTask.dequeueReusableCell(withIdentifier: "TaskTVC", for: indexPath) as! TaskTVC
            let dictTask = self.homeListArray?.tasks?[indexPath.row]
            cell.titleLbl.text = dictTask?.title ?? ""
            cell.timeTxt.attributedText = self.attributedLabel(date: self.label(for: Date(timeIntervalSince1970: Double(dictTask?.startEpochTime ?? "0") ?? 0)), time: self.setTimeLbl(from: dictTask?.startEpochTime ?? "0"), image: UIImage(named: "Vector_123")!, type: (self.getRepeatName(from: dictTask?.repeatType ?? 0)))
            cell.descriptionLbl.text = dictTask?.description
            cell.descriptionLbl.isHidden = (dictTask?.description ?? "") == ""
            cell.btnMarkComplete.isHidden = Date() <= Date(timeIntervalSince1970: Double(dictTask?.startEpochTime ?? "0") ?? 0)
            cell.btnMarkComplete.tag = indexPath.row
            cell.btnMarkComplete.addTarget(self, action: #selector(self.btnMarkComplete(sender:)), for: .touchUpInside)
            return cell
        }
        if tableView == self.tableViewRemainder{
            let cell = tableViewRemainder.dequeueReusableCell(withIdentifier: "RemainderTVC", for: indexPath) as! RemainderTVC
            guard let reminderDict = self.homeListArray?.reminders?[indexPath.row] else {
                return cell
            }
            for (i, colorName) in self.colr.enumerated() {
                if indexPath.row % self.colr.count == i {
                    cell.colorView.backgroundColor = UIColor(named: colorName)
                    break
                }
            }
            cell.meetingLbl.text = reminderDict.title ?? ""
            cell.timeLbl.attributedText = self.attributedLabel(date: self.label(for: Date(timeIntervalSince1970: Double(reminderDict.startEpochTime ?? "0") ?? 0)), time: self.setTimeLbl(from: reminderDict.startEpochTime ?? "0"), image: UIImage(named: "Vector_123")!, type: (self.getRepeatName(from: reminderDict.repeatType ?? 0)))
            cell.redesignLbl.text = reminderDict.description
            cell.redesignLbl.isHidden = (reminderDict.description ?? "") == ""
            cell.btnMoreOptions.isHidden = true
            return cell
        }
        
        
        if tableView == self.tableViewEvents{
            let cell = self.tableViewEvents.dequeueReusableCell(withIdentifier: "EventTVC", for: indexPath) as! EventTVC
            guard let eventData = self.homeListArray?.events?[indexPath.row] else {
                return cell
            }
            cell.lblTitle.text = eventData.title
            cell.lblDescription.text = eventData.description
            cell.lblLocation.text = "\(eventData.loc_name ?? ""), " + "\(eventData.address ?? "")"
            cell.startEndDate.text = "\(eventData.start_epoch_time?.getEventDate ?? "0") - \(eventData.end_epoch_time?.getEventDate ?? "0")"
            cell.startEndTimeLbl.text = "\(eventData.start_epoch_time?.getEventTime ?? "0") - \(eventData.end_epoch_time?.getEventTime ?? "0")"
            return cell
        }
        return UITableViewCell()
    }
    
    @objc func btnMarkComplete(sender: UIButton) {
        if let dict = self.homeListArray?.tasks?[sender.tag]{
            self.homeVM?.completeTaskIdApi(id: dict.id ?? 0, calendarId: dict.calendarId ?? "", date: Date(timeIntervalSince1970: Double(dict.startEpochTime ?? "0") ?? 0))
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == tableViewTask{
            let vc = TodayTaskVC()
            self.navigationController?.navigationBar.isHidden = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
        if tableView == tableViewRemainder{
            let vc = ReminderListVC()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
        if tableView == tableViewEvents{
            let vc = EventsListVC()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func label(for date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        
        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else {
            return formatter.string(from: date)
        }
    }
    
    func getRepeatName(from repeatType: Int?) -> String {
        guard let type = repeatType else { return "No Repeat" }
        switch type {
        case 0: return "Does not repeat"
        case 1: return "Multiple times a day"
        case 2: return "Daily"
        case 3: return "Weekly"
        case 4: return "Monthly"
        case 5: return "Yearly"
        default: return "Custom"
        }
    }
    
    func setTimeLbl(from dateString: String) -> String {
        let date = Date(timeIntervalSince1970: Double(dateString) ?? 0)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        return dateFormatter.string(from: date)
    }
    
    func attributedLabel(date: String,time:String, image: UIImage, type:String) -> NSAttributedString {
        // Create an attachment for the image
        let attachment = NSTextAttachment()
        attachment.image = image
        attachment.bounds = CGRect(x: 0, y: 0, width: 10.98, height: 9.2)
        let attachmentString = NSAttributedString(attachment: attachment)
        
        // Combine image + text
        let fullString = NSMutableAttributedString()
        fullString.append(NSAttributedString(string: "\(date) , \(time)  "))
        fullString.append(attachmentString)
        fullString.append(NSAttributedString(string: "  \(type)"))
        return fullString
    }
    
    
    override func observeValue(
        forKeyPath keyPath: String?,
        of object: Any?,
        change: [NSKeyValueChangeKey : Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        guard keyPath == "contentSize",
              let tableView = object as? UITableView else { return }
        
        if tableView == self.tableViewEvents {
            self.tableViewEventHeight.constant = tableView.contentSize.height == 0 ?  128 : tableView.contentSize.height
        } else if tableView == self.tableViewTask {
            self.tableViewTaskHeight.constant = tableView.contentSize.height == 0 ?  80 : tableView.contentSize.height
        }
        else if tableView == self.tableViewRemainder {
            self.tableViewRemainderHeight.constant = tableView.contentSize.height == 0 ?  128 : tableView.contentSize.height
        }
    }
}

extension HomeVC : HomeProtocol{
    func completeTask(calendarId: String, date: Date, id: Int) {
        self.homeVM?.homeApiCall(filter: "0", search_query: "")
        EventAndTaskManager.shared.markCompleteTask(on: date, calendarId: calendarId)
    }
    
    func updateSucess() {
        self.homeListArray = self.homeVM?.homeList.first
        self.fitnessTrackerArray = self.homeVM?.homeList.first?.fitnessTracker ?? []
        self.reloadUI()
        self.scrollView.isHidden = false
    }
    
    func reloadUI(){
        self.taskBtn.isHidden = (self.homeListArray?.tasks?.count ?? 0) != 0
        self.taskArrowBtn.isHidden = (self.homeListArray?.tasks?.count ?? 0) == 0
        self.addTaskBtn.isHidden = (self.homeListArray?.tasks?.count ?? 0) == 0
        self.tableViewTask.isHidden = (self.homeListArray?.tasks?.count ?? 0) == 0
        self.eventsBtn.isHidden = (self.homeListArray?.events?.count ?? 0) != 0
        self.eventsArrowBtn.isHidden = (self.homeListArray?.events?.count ?? 0) == 0
        self.tableViewEvents.isHidden = (self.homeListArray?.events?.count ?? 0) == 0
        self.reminderBtn.isHidden = (self.homeListArray?.reminders?.count ?? 0) != 0
        self.reminderArrowBtn.isHidden = (self.homeListArray?.reminders?.count ?? 0) == 0
        self.addReminderBtn.isHidden = (self.homeListArray?.reminders?.count ?? 0) == 0
        self.tableViewRemainder.isHidden = (self.homeListArray?.reminders?.count ?? 0) == 0
        self.fitnessBtn.isHidden = (self.homeListArray?.fitnessTracker?.count ?? 0) != 0
        self.addFitnessBtn.isHidden = (self.homeListArray?.fitnessTracker?.count ?? 0) == 0
        self.fitnessCollectionViewCell.isHidden = (self.homeListArray?.fitnessTracker?.count ?? 0) == 0
        self.fitnessCollectionViewCell.reloadData()
        self.tableViewTask.reloadData()
        self.tableViewRemainder.reloadData()
        self.tableViewEvents.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()
    }
}

extension HomeVC: HMHomeManagerDelegate {
    
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        if manager.homes.isEmpty {
            print("Authorized, but no homes configured")
            self.showAuthorizationAlert()
        } else {
            print("Authorized with homes available")
            let vc = TuyaSmartVC()
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func showAuthorizationAlert() {
        let alert = UIAlertController(
            title: "HomeKit Access Required",
            message: "Please enable HomeKit access in Settings to control your smart devices.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .destructive, handler: nil))
        alert.addAction(UIAlertAction(title: "Go to Settings", style: .default, handler: { _ in
            if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                if UIApplication.shared.canOpenURL(appSettings) {
                    UIApplication.shared.open(appSettings, options: [:], completionHandler: nil)
                }
            }
        }))
        self.present(alert, animated: true, completion: nil)
    }
}

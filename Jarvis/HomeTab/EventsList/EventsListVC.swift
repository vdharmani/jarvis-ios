//
//  EventsListVC.swift
//  Jarvis
//
//  Created by dr mac on 31/01/25.
//

import UIKit
import CoreLocation

class EventsListVC: UIViewController,CLLocationManagerDelegate {
    @IBOutlet weak var eventTableView: UITableView!
    
    var allCalendarEventVM:AllCalendarEventVM?
    var perPage = 10
    var pageNo = 1
    var lat :String?
    var long:String?
    var totalCount: Int = 0
    var isLoading: Bool = false
    var isViewing: Bool = false
    var eventsArray:[GetAllCalendarData] = []
    let locationManager = CLLocationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
        self.getCurrentLocation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.pageNo = 1
        self.allCalendarEventVM?.getEventsApi(user_latitude: self.lat ?? "", user_longitude: self.long ?? "", per_page: self.perPage, search_query: "", page_no: self.pageNo)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.view.subviews.forEach { subview in
            if ((subview as? EditDeleteView) != nil) {
                subview.removeFromSuperview()
            }
        }
    }
    
    
    
    func getCurrentLocation() {
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
        self.locationManager.requestWhenInUseAuthorization()
        self.locationManager.startUpdatingLocation()
    }
    
    func setUp(){
        self.allCalendarEventVM = AllCalendarEventVM(observer: self)
        self.eventTableView.delegate = self
        self.eventTableView.dataSource = self
        self.eventTableView.register(UINib(nibName: "EventsListTableCell", bundle: nil), forCellReuseIdentifier: "EventsListTableCell")
        // Add this to handle screen taps
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleScreenTap(_:)))
        tapGesture.cancelsTouchesInView = false // Allows table selection to still work
        tapGesture.delegate = self
        self.view.addGestureRecognizer(tapGesture)
    }
    
    @objc func handleScreenTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self.view)
        
        self.view.subviews.forEach { subview in
            if let editDeleteView = subview as? EditDeleteView {
                // Hide it only if the tap was OUTSIDE the popup
                if !editDeleteView.frame.contains(location) {
                    editDeleteView.removeFromSuperview()
                }
            }
        }
    }
    
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAdd(_ sender: Any) {
        let vc = AllCalendarEventVC()
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension EventsListVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.allCalendarEventVM?.getAllCalendarData?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EventsListTableCell", for: indexPath) as! EventsListTableCell
        
        guard let data = self.allCalendarEventVM?.getAllCalendarData?[indexPath.row]  else {
            return cell
        }
        cell.titleLbl.text = data.title ?? ""
        cell.placeLbl.text = "\(data.locName ?? ""), " + "\(data.address ?? "")"
        cell.detailLbl.text = data.description ?? ""
        cell.dateLbl.text = "\(data.startEpochTime?.getEventDate ?? "") - \(data.endEpochTime?.getEventDate ?? "")"
        cell.timeLbl.text = "\(data.startEpochTime?.getEventTime ?? "") - \(data.endEpochTime?.getEventTime ?? "")"
        cell.btnMoreOptions.tag = indexPath.row
        cell.btnMoreOptions.addTarget(self, action: #selector(self.btnMoreOption(sender:)), for: .touchUpInside)
        return cell
    }
    
    @objc func btnMoreOption(sender: UIButton) {
        let buttonPosition = sender.convert(sender.bounds.origin, to: self.view)
        var shouldRemove = false
        self.view.subviews.forEach { subview in
            if let editDeleteView = subview as? EditDeleteView {
                if editDeleteView.tag == sender.tag {
                    shouldRemove = true
                    subview.removeFromSuperview()
                } else {
                    subview.removeFromSuperview()
                }
            }
        }
        if !shouldRemove {
            let editDeleteView = EditDeleteView(position: CGPoint(x: buttonPosition.x - 175, y: buttonPosition.y + 20))
            editDeleteView.tag = sender.tag
            editDeleteView.callClosure = { value in
                switch value {
                case 0:
                    let vc = AllCalendarEventVC()
                    vc.eventDetails = self.allCalendarEventVM?.getAllCalendarData?[sender.tag]
                    self.navigationController?.navigationBar.isHidden = true
                    self.navigationController?.pushViewController(vc, animated: true)
                case 1:
                    let vc = DeleteEventVC()
                    vc.eventId = self.allCalendarEventVM?.getAllCalendarData?[sender.tag].id
                    vc.deleteEvent = { id in
                        self.allCalendarEventVM?.deleteEventIDApi(id: id)
                    }
                    vc.modalPresentationStyle = .overFullScreen
                    self.navigationController?.present(vc, animated: false)
                default : break
                }
            }
            self.view.addSubview(editDeleteView)
            editDeleteView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                editDeleteView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: buttonPosition.x - 175),
                editDeleteView.topAnchor.constraint(equalTo: self.view.topAnchor, constant: buttonPosition.y + 20),
                editDeleteView.widthAnchor.constraint(equalToConstant: 200),
                editDeleteView.heightAnchor.constraint(equalToConstant: 100)
            ])
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.subviews.forEach { subview in
            if ((subview as? EditDeleteView) != nil) {
                subview.removeFromSuperview()
            }
        }
        
        if self.isLoading { return }
        if self.allCalendarEventVM?.getAllCalendarData?.count ?? 0 < self.totalCount {
            let contentHeight = scrollView.contentSize.height
            let offsetY = scrollView.contentOffset.y
            let height = scrollView.frame.size.height
            
            if offsetY > contentHeight - height {
                self.pageNo += 1
                self.isLoading = true
                self.allCalendarEventVM?.getEventsApi(user_latitude: lat ?? "", user_longitude: long ?? "", per_page: perPage, search_query: "", page_no: pageNo)
            }
        }
    }
}


extension EventsListVC: AllCalenderEventProtocol{
    func tokenNil() {
        self.sceneDelegate?.setRoot()
        
    }
    
    func getAllEventsListSuccess() {
        let fullData = self.allCalendarEventVM?.getAllCalendarData ?? []
        self.totalCount = self.allCalendarEventVM?.totalCount ?? 0
        if self.pageNo == 1 {
            let end = min(perPage, fullData.count)
            self.eventsArray = Array(fullData.prefix(end))
        } else {
            let start = self.eventsArray.count
            let end = min(start + perPage, fullData.count)
            if start < end {
                self.eventsArray.append(contentsOf: fullData[start..<end])
            }
        }
        self.isLoading = false
        self.eventTableView.reloadData()
    }
    
    func deleteEventSuccess() {
        self.eventTableView.reloadData()
    }
    
    func getEventIdSuccess() {    }
    
    func editEventSuccess() {    }
    
    func allEventSuccess() {    }
}

// MARK: - UIGestureRecognizerDelegate
extension EventsListVC: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Prevent the tap gesture from firing if the user tapped a button
        if touch.view is UIButton {
            return false
        }
        return true
    }
}

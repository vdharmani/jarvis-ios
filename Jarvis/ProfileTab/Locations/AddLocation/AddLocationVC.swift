//
//  AddLocationVC.swift
//  Jarvis
//
//  Created by dr mac on 03/02/25.
//

import UIKit
import MapKit

class AddLocationVC: UIViewController {
    @IBOutlet weak var locationTableView: UITableView!
    @IBOutlet weak var locationText: UITextField!
    
    private let searchCompleter = MKLocalSearchCompleter()
    private var searchResults: [MKLocalSearchCompletion] = []
    
    var selectLocation : ((MKLocalSearchCompletion,String,String)->())?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    func setUp(){
        self.searchCompleter.delegate = self
        self.searchCompleter.resultTypes = [.address, .pointOfInterest]
        self.locationTableView.delegate = self
        self.locationTableView.dataSource = self
        self.locationTableView.register(UINib(nibName: "AddLocationssTableCell", bundle: nil), forCellReuseIdentifier: "AddLocationssTableCell")
        self.locationText.addTarget(self,action: #selector(textDidChange),for: .editingChanged)
    }
    
    @objc private func textDidChange() {
        self.searchCompleter.queryFragment = self.locationText.text ?? ""
     }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension AddLocationVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.searchResults.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AddLocationssTableCell", for: indexPath) as! AddLocationssTableCell
        let dict = self.searchResults[indexPath.row]
        cell.titleLbl.text = dict.title
        cell.addressLbl.text = dict.subtitle
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.view.endEditing(true)
        let completion = self.searchResults[indexPath.row]
        
        let searchRequest = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: searchRequest)
        self.showLoader()
        search.start { [weak self] response, error in
            guard let self = self else { return }
            self.hideLoader()
            if let error = error {
                print("Location search error:", error.localizedDescription)
                return
            }
            
            guard let coordinate = response?.mapItems.first?.placemark.coordinate else {
                print("No coordinate found")
                return
            }
            
            let latitude = "\(coordinate.latitude)"
            let longitude = "\(coordinate.longitude)"
            
            print("Latitude:", latitude)
            print("Longitude:", longitude)
            
            // Optional: pass data back
            self.selectLocation?(completion,latitude,longitude)
            self.navigationController?.popViewController(animated: true)
        }
    }
}

extension AddLocationVC: MKLocalSearchCompleterDelegate {

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        self.searchResults = completer.results.filter({$0.subtitle != ""})
        self.locationTableView.reloadData()
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        self.searchResults = []
        self.locationTableView.reloadData()
        print("Search error: \(error.localizedDescription)")
    }
}

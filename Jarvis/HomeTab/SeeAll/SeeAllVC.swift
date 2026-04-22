//
//  SeeAllVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit
import SVProgressHUD

class SeeAllVC: UIViewController {
    @IBOutlet weak var seeTableView: UITableView!
    var itemsMusictArray = [Any]()
    var itemsSearchMusictArray = [Any]()
    var selctionRow:Int = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        setUp()
    }
    
    func setUp(){
        seeTableView.delegate = self
        seeTableView.dataSource = self
        seeTableView.register(UINib(nibName: "SeeAllTableViewCell", bundle: nil), forCellReuseIdentifier: "SeeAllTableViewCell")
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
            let query = "bollywood"
            UserApiModel().getAppleITunesApi(token: "", path: query, parameters: nil) { (response, status) in
                switch status {
                case .success:
                    if let valueData  = response as? NSDictionary {
                        if let items = valueData["results"] as? [[String:Any]] {
                        self.trackParseDeezer(tracks: items)
                        }
                    }
                case .error(let error):
                    print(error!)
                case .failure:
                    print("failure")
                }
            }
        
    }
    
    
    func trackParseDeezer(tracks:[Any]) {
        self.itemsMusictArray.removeAll()
        self.itemsSearchMusictArray.removeAll()
        
        for dictInfo in tracks {
            if let dict = dictInfo as? [String:Any] {
                
                if let trckUrl = dict["previewUrl"] as? String , !trckUrl.isEmpty { //dict["preview"] as? String , !trckUrl.isEmpty {
                    let track = NSMutableDictionary.init()
                    track.setValue(trckUrl, forKey: "previewUrl")
                    track.setValue(dict["trackName"] as? String ?? "", forKey: "trackName")//title
                    track.setValue(dict["collectionId"] as? Int ?? 0, forKey: "collectionId")//id
                    track.setValue(dict["artworkUrl100"] as? String ?? "", forKey: "artworkUrl100")
                    track.setValue(dict["collectionName"] as? String ?? "", forKey: "collectionName")
                    
                    track.setValue(dict["artistName"] as? String ?? "", forKey: "artistName")
                    
                    
                    if let trackID =  dict["trackId"] as? Int {
                        track.setValue(String(trackID), forKey: "trackId")
                    }else {
                        track.setValue(dict["trackId"] as? String ?? "", forKey: "trackId")
                    }
                    
                    track.setValue(dict["wrapperType"] as? String ?? "", forKey: "wrapperType")
                    
                    if let du = dict["trackTimeMillis"] as? Int {// duration
                        track.setValue(du, forKey: "trackTimeMillis")
                    }
                    
                              track.setValue(dict["artistId"] as? Int ?? 0, forKey: "artistId")
                              track.setValue(dict["artistViewUrl"] as? String ?? "", forKey: "artistViewUrl")
                              track.setValue(dict["artworkUrl30"] as? String ?? "", forKey: "artworkUrl30")
                              track.setValue(dict["artworkUrl60"] as? String ?? "", forKey: "artworkUrl60")
                              track.setValue(dict["collectionArtistId"] as? Int ?? 0, forKey: "collectionArtistId")
                              track.setValue(dict["collectionArtistName"] as? String ?? "", forKey: "collectionArtistName")
                              track.setValue(dict["collectionCensoredName"] as? String ?? "", forKey: "collectionCensoredName")
                              track.setValue(dict["collectionExplicitness"] as? String ?? "", forKey: "collectionExplicitness")
                              track.setValue(dict["collectionPrice"] as? Double ?? 0.0, forKey: "collectionPrice")
                              track.setValue(dict["collectionViewUrl"] as? String ?? "", forKey: "collectionViewUrl")
                              track.setValue(dict["country"] as? String ?? "", forKey: "country")
                              track.setValue(dict["currency"] as? String ?? "", forKey: "currency")
                              track.setValue(dict["discCount"] as? Int ?? 0, forKey: "discCount")
                              track.setValue(dict["discNumber"] as? Int ?? 0, forKey: "discNumber")
                              track.setValue(dict["isStreamable"] as? Bool ?? false, forKey: "isStreamable")
                              track.setValue(dict["kind"] as? String ?? "", forKey: "kind")
                              track.setValue(dict["primaryGenreName"] as? String ?? "", forKey: "primaryGenreName")
                              track.setValue(dict["releaseDate"] as? String ?? "", forKey: "releaseDate")
                              track.setValue(dict["trackCensoredName"] as? String ?? "", forKey: "trackCensoredName")
                              track.setValue(dict["trackCount"] as? Int ?? 0, forKey: "trackCount")
                              track.setValue(dict["trackExplicitness"] as? String ?? "", forKey: "trackExplicitness")
                              track.setValue(dict["trackNumber"] as? Int ?? 0, forKey: "trackNumber")
                              track.setValue(dict["trackPrice"] as? Double ?? 0.0, forKey: "trackPrice")
                              track.setValue(dict["trackViewUrl"] as? String ?? "", forKey: "trackViewUrl")
                              track.setValue(dict["trackTimeMillis"] as? Int ?? 0, forKey: "trackTimeMillis")
                              track.setValue(dict["wrapperType"] as? String ?? "", forKey: "wrapperType")
                    self.itemsMusictArray.append(track)
                }
            }
        }
        
        self.itemsSearchMusictArray += self.itemsMusictArray
        print(self.itemsSearchMusictArray , "MUSICARRAY")
        DispatchQueue.main.async {
            SVProgressHUD.dismiss()
            self.seeTableView.reloadData()
        }
    }

    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}
extension SeeAllVC: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return itemsSearchMusictArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SeeAllTableViewCell", for: indexPath) as! SeeAllTableViewCell
        if let track = self.itemsSearchMusictArray[indexPath.row] as? NSDictionary {
           cell.titleNameLbl.text  = track["trackName"] as? String
           cell.singerLbl.text  = track["collectionName"] as! String
           let url = URL(string: track["artworkUrl100"] as! String)
           cell.musicImage.sd_setImage(with: url)
       }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
         return 95
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let dict = self.itemsSearchMusictArray[indexPath.row] as? [String:Any] {
            self.selctionRow = indexPath.row
            var thumbImage = ""
            if let picture = dict["artworkUrl100"] as? String {
                thumbImage = picture
            }
            let playbackSeconds = String(dict["trackTimeMillis"] as! Int)
            let dictInfo : [String:Any] = ["previewUrl":dict["previewUrl"] as! String, "collectionName":dict["collectionName"] as! String ,"trackName":dict["trackName"] as! String ,"collectionId":dict["collectionId"] as? Int ?? 0,"artistName":dict["artistName"] as! String,"trackId":dict["trackId"] as? String ?? "" ,"trackTimeMillis":playbackSeconds,"trackType":"track","artistId":"","artworkUrl100":thumbImage]
            
            let vc = MusicPlayVC()
     
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
        }
    }
}

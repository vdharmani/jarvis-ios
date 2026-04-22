//
//  SearchMusicVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit
import SVProgressHUD

class SearchMusicVC: UIViewController{
    @IBOutlet weak var searcTableView: UITableView!
    @IBOutlet weak var searcText: UITextField!
    var searchBlock: DispatchWorkItem?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc func updateSpotifyTrackList(){
        DispatchQueue.main.async {
            self.searcTableView.reloadData()
        }
    }
    
    func setUp(){
        self.searcTableView.delegate = self
        self.searcTableView.dataSource = self
        self.searcTableView.register(UINib(nibName: "SeeAllTableViewCell", bundle: nil), forCellReuseIdentifier: "SeeAllTableViewCell")
        self.searcText.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        SpotifyManager.shared.searchSpotifySong(search: "Top song")
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateSpotifyTrackList), name: .spotifyTrackUpdated, object: nil)
    }
    
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text, !text.isEmpty else { return }
        self.searchBlock?.cancel()
        self.searchBlock = DispatchWorkItem {
            SpotifyManager.shared.searchSpotifySong(search: text)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: self.searchBlock!)
    }
    
    
    @IBAction func btnBackj(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension SearchMusicVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return SpotifyManager.shared.spotifySearchedTrackList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SeeAllTableViewCell", for: indexPath) as! SeeAllTableViewCell
        
        let track = SpotifyManager.shared.spotifySearchedTrackList[indexPath.row]
        
        // Track Name
        cell.titleNameLbl.text = track.album?.name
        
        // Artist Name
        cell.singerLbl.text = track.artists?.first?.name
        
        // Artwork
        if let artworkUrl = track.album?.images?.first?.url,let url = URL(string: artworkUrl) {
            cell.musicImage.sd_setImage(with: url)
        } else {
            cell.musicImage.image = UIImage(named: "placeholder") // optional placeholder
        }
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 95
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let uri = SpotifyManager.shared.spotifySearchedTrackList[indexPath.row].uri{
            SpotifyManager.shared.linkedSpotiy(uri: uri)
        }
    }
    
}

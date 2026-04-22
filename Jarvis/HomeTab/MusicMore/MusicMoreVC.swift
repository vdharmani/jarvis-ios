//
//  MusicMoreVC.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//

import UIKit
import SVProgressHUD

class MusicMoreVC: UIViewController{
    @IBOutlet weak var musicCollectionView: UICollectionView!
    var listArray = ["Recently Played","Songs List"]
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUp()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    func setUp(){
        NotificationCenter.default.addObserver(self, selector: #selector(self.updateSpotifyTrackList), name: .spotifyTrackUpdated, object: nil)
        
        self.musicCollectionView.isHidden = SpotifyManager.shared.spotifyAllTrackList.count == 0
        self.listArray = SpotifyManager.shared.recentPlayedTrack.count == 0 ? ["Songs List"] : ["Recently Played","Songs List"]
        
        self.musicCollectionView.register(UINib(nibName: "MusicTitleSectionView", bundle: nil),forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,withReuseIdentifier: "MusicTitleSectionView")
        
        self.musicCollectionView.register(UINib(nibName: "MusicMoreCollectionCell", bundle: nil), forCellWithReuseIdentifier: "MusicMoreCollectionCell")
        self.musicCollectionView.register(UINib(nibName: "RecentPlayCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "RecentPlayCollectionViewCell")
        
        self.musicCollectionView.dataSource = self
        self.musicCollectionView.delegate = self
        SpotifyManager.shared.gettingAllSongs()
        SpotifyManager.shared.getRecentPlayedSpotifyTrack()
    }
    
    @objc func updateSpotifyTrackList(){
        DispatchQueue.main.async {
            self.listArray = SpotifyManager.shared.recentPlayedTrack.count == 0 ? ["Songs List"] : ["Recently Played","Songs List"]
            self.musicCollectionView.isHidden = SpotifyManager.shared.spotifyAllTrackList.count == 0
            self.musicCollectionView.reloadData()
        }
    }
    
    @IBAction func jBtnAction(_ sender: Any) {
        let vc = TalkJarvisVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnSearch(_ sender: Any) {
        let vc = SearchMusicVC()
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension MusicMoreVC: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return self.listArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView,viewForSupplementaryElementOfKind kind: String,at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind,withReuseIdentifier: "MusicTitleSectionView",for: indexPath) as! MusicTitleSectionView
        header.titleLbl.text = self.listArray[indexPath.section]
        return header
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if SpotifyManager.shared.recentPlayedTrack.count == 0{
            return SpotifyManager.shared.spotifyAllTrackList.count
        }
        else{
            return section == 0 ? 1 : SpotifyManager.shared.spotifyAllTrackList.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if SpotifyManager.shared.recentPlayedTrack.count == 0{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MusicMoreCollectionCell",for: indexPath) as! MusicMoreCollectionCell
            let dict = SpotifyManager.shared.spotifyAllTrackList[indexPath.row]
            cell.artistNameLbl.text = dict.artists?.first?.name
            cell.songNameLbl.text = dict.album?.name
            if let imageUrl = dict.album?.images?.first?.url, let url = URL(string: imageUrl) {
                cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
            }
            else {
                cell.musicImage.image = UIImage(named: "placeholder")
            }
            return cell
        }
        else{
            if indexPath.section == 0 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RecentPlayCollectionViewCell",for: indexPath) as! RecentPlayCollectionViewCell
                cell.reloadCollection()
                return cell
            }
            else{
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MusicMoreCollectionCell",for: indexPath) as! MusicMoreCollectionCell
                let dict = SpotifyManager.shared.spotifyAllTrackList[indexPath.row]
                cell.artistNameLbl.text = dict.artists?.first?.name
                cell.songNameLbl.text = dict.album?.name
                if let imageUrl = dict.album?.images?.first?.url, let url = URL(string: imageUrl) {
                    cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
                }
                else {
                    cell.musicImage.image = UIImage(named: "placeholder")
                }
                return cell
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout,referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 40)
    }
    
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout,sizeForItemAt indexPath: IndexPath) -> CGSize {
        if SpotifyManager.shared.recentPlayedTrack.count == 0{
            return CGSize(width: (collectionView.frame.width / 2) - 5, height: 150)
        }
        else{
            if indexPath.section == 0 {
                return CGSize(width: collectionView.frame.width, height: 150)
            }
            else{
                return CGSize(width: (collectionView.frame.width / 2) - 5, height: 150)
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout,minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView,layout collectionViewLayout: UICollectionViewLayout,minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
}


extension MusicMoreVC: UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if SpotifyManager.shared.recentPlayedTrack.count == 0{
            if let uri = SpotifyManager.shared.spotifyAllTrackList[indexPath.row].uri{
                SpotifyManager.shared.linkedSpotiy(uri: uri)
            }
        }
        else{
            if indexPath.section == 0 {
                if let uri = SpotifyManager.shared.recentPlayedTrack[indexPath.row].track_url{
                    SpotifyManager.shared.linkedSpotiy(uri: uri)
                }
            }
            else{
                if let uri = SpotifyManager.shared.spotifyAllTrackList[indexPath.row].uri{
                    SpotifyManager.shared.linkedSpotiy(uri: uri)
                }
            }
        }
    }
}

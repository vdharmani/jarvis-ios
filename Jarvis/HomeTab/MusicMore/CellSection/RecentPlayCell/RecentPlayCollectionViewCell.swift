//
//  RecentPlayCollectionViewCell.swift
//  Jarvis
//
//  Created by dharmani on 07/01/26.
//

import UIKit

class RecentPlayCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var musicCollectionView: UICollectionView!

    override func awakeFromNib() {
        super.awakeFromNib()
    
    }
    
    func reloadCollection(){
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        self.musicCollectionView.collectionViewLayout = layout
        self.musicCollectionView.delegate = self
        self.musicCollectionView.dataSource = self
        self.musicCollectionView.register(UINib(nibName: "MusicMoreCollectionCell", bundle: nil), forCellWithReuseIdentifier: "MusicMoreCollectionCell")
        self.musicCollectionView.reloadData()
    }
}


extension RecentPlayCollectionViewCell: UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return SpotifyManager.shared.recentPlayedTrack.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MusicMoreCollectionCell", for: indexPath) as! MusicMoreCollectionCell
        let dict = SpotifyManager.shared.recentPlayedTrack[indexPath.row]
        cell.artistNameLbl.text = dict.artist_name
        cell.songNameLbl.text = dict.track_name
        if let imageUrl = dict.track_image, let url = URL(string: imageUrl) {
            cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
        }
        else {
            if let data = dict.imageData {
                cell.musicImage.image = UIImage(data: data)
            }
            else{
                cell.musicImage.image = UIImage(named: "placeholder")
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width / 2.8, height: collectionView.frame.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
}

extension RecentPlayCollectionViewCell: UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let uri = SpotifyManager.shared.recentPlayedTrack[indexPath.row].track_url{
            SpotifyManager.shared.linkedSpotiy(uri: uri)
        }
    }
}

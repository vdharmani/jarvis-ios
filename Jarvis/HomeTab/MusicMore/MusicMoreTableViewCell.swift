//
//  MusicMoreTableViewCell.swift
//  Jarvis
//
//  Created by dr mac on 28/01/25.
//
protocol MusicUpdate{
    func updateMusic()
}

protocol MusicMoreTableViewCellDelegate: AnyObject {
    func didSelectMusicItem(with dict: [String: Any], at index: Int)
}
import UIKit

class MusicMoreTableViewCell: UITableViewCell {
    @IBOutlet weak var musicCollectionView: UICollectionView!
    @IBOutlet weak var btnSeeAll: UIButton!
    @IBOutlet weak var titleLbl: UILabel!
    var isRecentPlayedList = Bool()
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func configureCell(){
        self.musicCollectionView.delegate = self
        self.musicCollectionView.dataSource = self
        self.musicCollectionView.register(UINib(nibName: "MusicMoreCollectionCell", bundle: nil), forCellWithReuseIdentifier: "MusicMoreCollectionCell")
        if self.isRecentPlayedList{
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .horizontal   // Default, but good to be explicit
            layout.minimumLineSpacing = 0
            layout.minimumInteritemSpacing = 0
            self.musicCollectionView.collectionViewLayout = layout
        }
        else{
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .vertical   // Default, but good to be explicit
            layout.minimumLineSpacing = 0
            layout.minimumInteritemSpacing = 0
            self.musicCollectionView.collectionViewLayout = layout
        }
        self.musicCollectionView.reloadData()
    }


    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
extension MusicMoreTableViewCell : UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if self.isRecentPlayedList == true{
            return SpotifyManager.shared.recentPlayedTrack.count
        }
        else{
            return SpotifyManager.shared.spotifyAllTrackList.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MusicMoreCollectionCell", for: indexPath) as! MusicMoreCollectionCell
        if self.isRecentPlayedList == true{
            let dict = SpotifyManager.shared.recentPlayedTrack[indexPath.row]
            cell.artistNameLbl.text = dict.artist_name ?? "No Name"
            cell.songNameLbl.text = dict.track_name ?? "No Name"
            // Load image with SDWebImage
            if let imageUrl = dict.track_image, let url = URL(string: imageUrl) {
                cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
            }
            else {
                if let data = dict.imageData{
                    cell.musicImage.image = UIImage(data: data)
                }
                else{
                    cell.musicImage.image = UIImage(named: "placeholder")
                }
            }
        }
        else{
            let dict = SpotifyManager.shared.spotifyAllTrackList[indexPath.row]
            cell.artistNameLbl.text = dict.artists?.first?.name ?? "No Name"
            cell.songNameLbl.text = dict.album?.name ?? "No Name"
            // Load image with SDWebImage
            if let imageUrl = dict.album?.images?.first?.url, let url = URL(string: imageUrl) {
                cell.musicImage.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
            }
            else {
                cell.musicImage.image = UIImage(named: "placeholder")
            }
        }
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if self.isRecentPlayedList{
            return CGSize(width: collectionView.frame.width / 2.8, height: collectionView.frame.height)
        }
        else{
            return CGSize(width: (collectionView.frame.width / 2) - 5, height: 150)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if self.isRecentPlayedList == true{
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

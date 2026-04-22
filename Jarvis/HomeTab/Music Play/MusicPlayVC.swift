//
//  MusicPlayVC.swift
//  Jarvis
//
//  Created by dr mac on 29/01/25.
//

import UIKit
import AVFoundation
import MediaPlayer
import SpotifyiOS

class MusicPlayVC: UIViewController{
    @IBOutlet weak var endTimeLbl: UILabel!
    @IBOutlet weak var startMusicTimeLbl: UILabel!
    @IBOutlet weak var artistNameLbl: UILabel!
    @IBOutlet weak var songNameLbl: UILabel!
    @IBOutlet weak var musicImage: UIImageView!
    @IBOutlet weak var slider: UISlider!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var prevButton: UIButton!
    var musicMoreVm:MusicMoreVM?
    var lastPlayedTrackUri:String?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.musicMoreVm = MusicMoreVM(observer: self)
        self.getPlayerState()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if SpotifyManager.shared.playerState == nil || SpotifyManager.shared.playerState?.isPaused == false{
            SpotifyManager.shared.pausePlayback()
        }
    }
    
    func getPlayerState() {
        SpotifyManager.shared.appRemote?.playerAPI?.getPlayerState { result, error in
            guard error == nil else { return }
            let playerState = result as! SPTAppRemotePlayerState
            self.updateViewWithPlayerState(playerState)
        }
    }
    
    private func updateViewWithPlayerState(_ playerState: SPTAppRemotePlayerState) {
        self.updatePlayPauseButtonState(playerState.isPaused)
        self.songNameLbl.text = playerState.track.name
        self.artistNameLbl.text = playerState.track.artist.name
        self.fetchAlbumArtForTrack(playerState.track) { image in
            self.updateAlbumArtWithImage(image)
        }
        self.updateViewWithRestrictions(playerState.playbackRestrictions)
    }
    
    private func updateAlbumArtWithImage(_ image: UIImage) {
        self.musicImage.image = image
        let transition = CATransition()
        transition.duration = 0.3
        transition.type = CATransitionType.fade
        self.musicImage.layer.add(transition, forKey: "transition")
    }
    
    private func updatePlayPauseButtonState(_ paused: Bool) {
        self.playButton.isSelected = paused
    }
    
    
    private func fetchAlbumArtForTrack(_ track: SPTAppRemoteTrack, callback: @escaping (UIImage) -> Void) {
        SpotifyManager.shared.appRemote?.imageAPI?.fetchImage(forItem: track, with:CGSize(width: 1000, height: 1000), callback: { image, error in
            guard error == nil else { return }
            let image = image as! UIImage
            if self.lastPlayedTrackUri != track.uri{
                self.lastPlayedTrackUri = track.uri
                var recent = SpotifyManager.shared.recentPlayedTrack.filter({$0.track_url != track.uri})
                recent.insert(SpotifyTrackData(artist_name: track.artist.name,track_url: track.uri,track_name: track.name,imageData: image.jpegData(compressionQuality: 1)), at: 0)
                SpotifyManager.shared.recentPlayedTrack = recent
                self.musicMoreVm?.saveSpotifyTrack(artist_name: track.artist.name, track_url: track.uri, track_name: track.name, track_image: image)
                NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
            }
            callback(image)
        })
    }
    
    private func updateViewWithRestrictions(_ restrictions: SPTAppRemotePlaybackRestrictions) {
        self.nextButton.isEnabled = restrictions.canSkipNext
        self.prevButton.isEnabled = restrictions.canSkipPrevious
    }
    
    
    @IBAction func startScrubbing(_ sender: UISlider) {
        
    }
    
    @IBAction func scrubbing(_ sender: UISlider) {
        
        
    }
    
    @IBAction func scrubbingValueChanged(_ sender: UISlider) {
        
    }
    
    @IBAction func btnDown(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func btnForward(_ sender: Any) {
        SpotifyManager.shared.skipNext()
    }
    
    @IBAction func btnBackward(_ sender: Any) {
        SpotifyManager.shared.skipPrevious()
    }
    
    @IBAction func playButton(_ sender: UIButton) {
        if SpotifyManager.shared.playerState == nil || SpotifyManager.shared.playerState?.isPaused == true{
            SpotifyManager.shared.startPlayback()
        } else {
            SpotifyManager.shared.pausePlayback()
        }
    }
}

extension MusicPlayVC:MusicMoreProtocol{
    func updateMusicSuccess() {}
    
    func saveMusicSuccess() {}
    
    func tokenNil() {}
}


extension Double {
    
    private var formatter: DateComponentsFormatter {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.minute, .second]
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad
        return formatter
    }
    
    func secondsToString() -> String {
        return formatter.string(from: self) ?? ""
    }
}

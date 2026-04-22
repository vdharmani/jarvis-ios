//
//  OnboardingCVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 13/01/25.
//

import UIKit
import AVFoundation
import AVKit


class OnboardingCVC: UICollectionViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var imageOnboarding: UIImageView!
    @IBOutlet weak var lblHead: UILabel!
    @IBOutlet weak var lblDescription: UILabel!
    
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    func configureCell(with imageUrl: String, videoUrl: String?) {
        imageOnboarding.sd_setImage(with: URL(string: imageUrl), placeholderImage: UIImage(named: "placeholder"))
        if let videoUrlString = videoUrl, let url = URL(string: videoUrlString) {
            self.setupVideoPlayer(url: url)
        }
    }
    
    private func setupVideoPlayer(url: URL) {
        player = AVPlayer(url: url)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.frame = imageOnboarding.bounds
        playerLayer?.videoGravity = .resizeAspectFill
        imageOnboarding.layer.addSublayer(playerLayer!)
    }

    func playVideo() {
//        imageOnboarding.isHidden = true
        player?.play()
    }

    func stopVideo() {
//        imageOnboarding.isHidden = false
        player?.pause()
    }
}



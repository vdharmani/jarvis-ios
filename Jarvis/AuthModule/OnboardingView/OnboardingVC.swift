//
//  OnboardingVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 13/01/25.
//

import UIKit
import SDWebImage

class OnboardingVC: UIViewController {
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var collectionView: UICollectionView!
    var currentPlayingCell: OnboardingCVC?

    var CurrentPage: Int = 0
    var imgArray = ["Group 2", "Group 1", "Group"]
    var headingArray = ["Voice Commands", "Task Management", "Sync Everything"]
    var descriptionArray = ["Use voice commands to easily navigate the app and access features hands-free.",
    "Stay organized and on track with easy task management.", "Connect your apps, health data, and smart devices for a smoother daily routine."]
    var dataArray = OnboardingData()
    var voiceVM:VoiceVM?
    var listArray = [VoiceOnboardingData]()
    var videoUrls = [
        "https://www.example.com/video1.mp4",
        "https://www.example.com/video2.mp4",
        "https://www.example.com/video3.mp4"
    ]
    override func viewDidLoad() {
        super.viewDidLoad()
        pageControl.currentPage = 0
        pageControl.numberOfPages = imgArray.count
        self.navigationController?.navigationBar.isHidden = true
        registerCollectionView()
        self.voiceVM = VoiceVM(observer: self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.voiceVM?.voiceLoginApi()
    }
    func registerCollectionView(){
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(UINib(nibName: "OnboardingCVC", bundle: nil), forCellWithReuseIdentifier: "OnboardingCVC")
    }
    

    @IBAction func btnSkip(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.voiceVM?.onBoardingStepApi()
    }
}


extension OnboardingVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.listArray.count //imgArray.count //self.dataArray.videos.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OnboardingCVC", for: indexPath) as! OnboardingCVC
        let dict = self.listArray[indexPath.row]
        cell.imageOnboarding.image = UIImage(named: imgArray[indexPath.row])
        cell.lblHead.text = self.headingArray[indexPath.row]
        cell.lblDescription.text = self.descriptionArray[indexPath.row]
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width) / 1, height: collectionView.frame.height)
    }
    

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
            return 0
        }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
           let cell = collectionView.cellForItem(at: indexPath) as? OnboardingCVC
           
           if currentPlayingCell == cell {
               cell?.stopVideo()
               currentPlayingCell = nil
           } else {
               currentPlayingCell?.stopVideo()
               cell?.playVideo()
               currentPlayingCell = cell
           }
       }

       func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
           currentPlayingCell?.stopVideo()
           currentPlayingCell = nil
       }
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.frame.width
        if width == 0 { return }
        
        // Calculate the page based on the horizontal offset center point
        let page = Int((scrollView.contentOffset.x + (width / 2)) / width)
        
        // Update Page Control
        pageControl.currentPage = page
        
        // Update Next Button Visibility
        // Use listArray.count if that is your source of truth
        let isLastPage = page == (self.listArray.count - 1)
        self.nextBtn.isHidden = !isLastPage
    }
        
}

extension OnboardingVC:VoiceProtocol{
    func OnboardigSuccess() {
        self.sceneDelegate?.setRoot()
    }
    
    func loginSuccess() {
        self.listArray = self.voiceVM?.voiceData ?? []
        self.collectionView.reloadData()
    }
    
    func tokenNil() {
        self.sceneDelegate?.setRoot()

    }
    
}

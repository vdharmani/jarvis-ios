//
//  SpotifyLinkedVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/01/25.
//

import UIKit
import SVProgressHUD

class SpotifyLinkedVC: UIViewController {
    
    var itemsMusictArraylastweek = [Any]()
    var itemsSearchMusictArraylastweek = [Any]()
    var itemsMusictArrayallSongs = [Any]()
    var itemsSearchMusictArrayallSongs = [Any]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.isHidden = true
//        JarvisVoiceManager.shared.delegate = self
//        JarvisVoiceManager.shared.requestPermissions { granted in
//        if granted {
//        JarvisVoiceManager.shared.startListening()
//                 } else {
//        print("Mic or speech permission denied.")
//                 }
//             }
    }
    

    @IBAction func btnBack(_ sender: Any) {
        NotificationCenter.default.post(name: NSNotification.Name("UpdateData"), object: nil)
        fetchMusicListAndReturnHome()
        checkMusicConnected() 
        if let navigationController = self.navigationController {
               let controllers = navigationController.viewControllers
               for controller in controllers {
                   if controller is HomeVC {  // Replace with your actual Controller 1 class name
                       navigationController.popToViewController(controller, animated: true)
                       break
                   }
               }
           }

    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
    }
    
    
    func checkMusicConnected() {
        var homeModel = HomeModel()
        UserApiModel().ItunesConnectApi(isConnected:1,model: homeModel) { response, error in
            //SVProgressHUD.dismiss()
            if let jsonResponse = response{
                if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                    let userModel = try? JSONDecoder().decode(LoginModel.self, from: parsedData)
                    if userModel?.code == 200 {
                        //self.observer?.deleteSuccess()
                        NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                    }else if userModel?.code == 403 || userModel?.code == 401{
                        //self.observer?.tokenNil()
                    }else{
                        NotificationAlert.notificationAlert(titles: userModel?.message ?? "")
                    }
                }
            }
        }
    }
    
    func trackParseDeezerAllSongsList(tracks:[Any]) {
        self.itemsMusictArrayallSongs.removeAll()
        self.itemsSearchMusictArrayallSongs.removeAll()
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
                    self.itemsMusictArrayallSongs.append(track)
                }
            }
        }
        self.itemsSearchMusictArrayallSongs += self.itemsMusictArrayallSongs
        print(self.itemsSearchMusictArrayallSongs , "MUSICARRAY")
//        DispatchQueue.main.async {
//            SVProgressHUD.dismiss()
//            self.musicTableViiew.reloadData()
//        }
    }
    
    func trackParseDeezerlastweek(tracks: [Any]) {
        // Reset previous lists
        self.itemsMusictArraylastweek.removeAll()
        self.itemsSearchMusictArraylastweek.removeAll()

        // Parse each song dictionary
        for dictInfo in tracks {
            if let dict = dictInfo as? [String: Any],
               let trckUrl = dict["previewUrl"] as? String, !trckUrl.isEmpty {
                
                let track = NSMutableDictionary()
                track.setValue(trckUrl, forKey: "previewUrl")
                track.setValue(dict["trackName"] as? String ?? "", forKey: "name")
                track.setValue(dict["collectionId"] as? Int ?? 0, forKey: "albumId")
                track.setValue(dict["artworkUrl100"] as? String ?? "", forKey: "picture")
                track.setValue(dict["collectionName"] as? String ?? "", forKey: "albumName")
                track.setValue(dict["artistName"] as? String ?? "", forKey: "artistName")
                
                // Handle trackId as Int or String
                if let trackID = dict["trackId"] as? Int {
                    track.setValue(String(trackID), forKey: "id")
                } else {
                    track.setValue(dict["trackId"] as? String ?? "", forKey: "id")
                }
                
                track.setValue(dict["wrapperType"] as? String ?? "", forKey: "type")
                
                // Duration
                if let du = dict["trackTimeMillis"] as? Int {
                    track.setValue(du, forKey: "playbackSeconds")
                }
                
                // Append parsed track
                self.itemsMusictArraylastweek.append(track)
            }
        }

        // Duplicate for search
        self.itemsSearchMusictArraylastweek += self.itemsMusictArraylastweek

        print(self.itemsSearchMusictArraylastweek, "MUSICBRowseARRAY")

        // Update UI
//        DispatchQueue.main.async {
//            SVProgressHUD.dismiss()
//            self.musicTableViiew.reloadData()
//        }
    }

    
    func loadOnlyITunesSongs() {
        UserApiModel().getAppleITunesApi(token: "", path: "bollywood", parameters: nil) { (response, status) in
            switch status {
            case .success:
                if let valueData = response as? NSDictionary,
                   let items = valueData["results"] as? [[String: Any]] {

                    // iTunesList initialized here
                    let iTunesList: [MusicModel] = items.compactMap { item in
                        MusicModel(
                            track_id: "\(item["trackId"] ?? "")",
                            track_name: item["trackName"] as? String,
                            track_price: "\(item["trackPrice"] ?? "")",
                            track_view_url: item["trackViewUrl"] as? String,
                            track_censored_name: item["trackCensoredName"] as? String,
                            track_time_millis: item["trackTimeMillis"] as? Int,
                            track_number: item["trackNumber"] as? Int,
                            track_count: item["trackCount"] as? Int,
                            artwork_url_100: item["artworkUrl100"] as? String
                        )
                    }

                    // Optional: use this for parsing UI preview
                    self.trackParseDeezerAllSongsList(tracks: items)

                    DataManager.shared.saveMusicList(iTunesList)
                    NotificationCenter.default.post(name: .listUpdated, object: iTunesList)

                    DispatchQueue.main.async {
                        if let navigationController = self.navigationController {
                            for controller in navigationController.viewControllers {
                                if let homeVC = controller as? HomeVC {
                                    homeVC.homeListArray?.music = iTunesList
                                    navigationController.popToViewController(homeVC, animated: true)
                                    break
                                }
                            }
                        }
                    }
                }
            case .error(let error):
                print("iTunes error:", error ?? "Unknown")
            case .failure:
                print("iTunes API failed")
            }
        }
    }

    
    func fetchMusicListAndReturnHome() {
        let signModel = SignupModel()
        let finalUrl = Constant.baseUrl + ApiName.getMusic
        
        UserApiModel().getMusicUpdateApi(model: signModel, urls: finalUrl) { response, error in
            if let data = response?["data"] as? [[String: Any]], !data.isEmpty {
                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: data, options: [])
                    let internalList: [MusicModel] = try JSONDecoder().decode([MusicModel].self, from: jsonData)
                    
                    DataManager.shared.saveMusicList(internalList)

                    // Save first internal music (optional)
                    if let firstMusic = internalList.first {
                        UserApiModel().saveMusicApii(model: firstMusic) { _, _ in
                            self.navigateBackToHome(with: internalList)
                        }
                    } else {
                        self.navigateBackToHome(with: internalList)
                    }
                } catch {
                    print("Error decoding internal songs: \(error)")
                    self.loadOnlyITunesSongs()
                }
            } else {
                // If no internal songs
                self.loadOnlyITunesSongs()
            }
        }
    }
    
    
    
    // Helper when internal songs are available
    func navigateBackToHome(with internalList: [MusicModel]) {
        UserApiModel().getAppleITunesApi(token: "", path: "bollywood", parameters: nil) { (response, status) in
            switch status {
            case .success:
                guard let valueData = response as? NSDictionary,
                      let items = valueData["results"] as? [[String: Any]] else {
                    print("Invalid iTunes data format")
                    return
                }

                let iTunesList: [MusicModel] = items.compactMap { item in
                    MusicModel(
                        track_id: "\(item["trackId"] ?? "")",
                        track_name: item["trackName"] as? String,
                        track_price: "\(item["trackPrice"] ?? "")",
                        track_view_url: item["trackViewUrl"] as? String,
                        track_censored_name: item["trackCensoredName"] as? String,
                        track_time_millis: item["trackTimeMillis"] as? Int,
                        track_number: item["trackNumber"] as? Int,
                        track_count: item["trackCount"] as? Int,
                        artwork_url_100: item["artworkUrl100"] as? String
                    )
                }

                let combinedList = internalList + iTunesList
                DataManager.shared.saveMusicList(combinedList)
                NotificationCenter.default.post(name: .listUpdated, object: combinedList)

                DispatchQueue.main.async {
                    if let navigationController = self.navigationController {
                        for controller in navigationController.viewControllers {
                            if let homeVC = controller as? HomeVC {
                                homeVC.homeListArray?.music = combinedList
                                navigationController.popToViewController(homeVC, animated: true)
                                break
                            }
                        }
                    }
                }
            case .error(let error):
                print("iTunes error: \(error ?? "Unknown")")
            case .failure:
                print("iTunes API failed")
            }
        }
        
        
    }
    





    
//    func fetchMusicListAndReturnHome() {
////        let params: [String: Any] = [:]  // Add actual parameters if required
//        let signModel = SignupModel()
//        let finalUrl = Constant.baseUrl + ApiName.getMusic
//        
//        UserApiModel().getMusicUpdateApi(model: signModel, urls: finalUrl) { response, error in
//            if let data = response?["data"] as? [[String: Any]] {
//                do {
//                    let jsonData = try JSONSerialization.data(withJSONObject: data, options: [])
//
//                    let musicList: [MusicModel] = try JSONDecoder().decode([MusicModel].self, from: jsonData)
//                    DataManager.shared.saveMusicList(musicList)  // Save to UserDefaults
//                    NotificationCenter.default.post(name: .listUpdated, object: musicList)
//                    DispatchQueue.main.async {
////                        if let navigationController = self.navigationController {
////                            for controller in navigationController.viewControllers {
////                                if controller as HomeVC {
////                                    controller.homeListArray?.music = musicList
////                                    navigationController.popToViewController(controller, animated: true)
////                                    break
////                                }
////                            }
////                        }
//                        if let navigationController = self.navigationController {
//                            for controller in navigationController.viewControllers {
//                                if let homeVC = controller as? HomeVC {
//                                    homeVC.homeListArray?.music = musicList
//                                    navigationController.popToViewController(homeVC, animated: true)
//                                    break
//                                }
//                            }
//                        }
//
//                    }
//
//                } catch {
//                    print("Music decoding failed:", error)
//                }
//            } else {
//                print("Music API response is empty or invalid")
//            }
//        }
//    }


}

//
//  MusicMoreVM.swift
//  Jarvis
//
//  Created by Dharmani Apps on 11/04/25.
//

import Foundation
import Alamofire
import SVProgressHUD

protocol MusicMoreProtocol {
    func updateMusicSuccess()
    func saveMusicSuccess()
    func tokenNil()
}

class MusicMoreVM{
    var observer:MusicMoreProtocol?
    var getMusicData:[getMusicUpdateData]?
    init(observer: MusicMoreProtocol? = nil) {
        self.observer = observer
    }
    
    //MARK: getMusicUpdateApi--------------------
    func getMusicUpdateApi(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking{
                    let signModel = SignupModel()
                    SVProgressHUD.show()
                    let finalUrl = Constant.baseUrl + ApiName.getMusic
                    UserApiModel().getMusicUpdateApi(model: signModel, urls: finalUrl) { response, error in
                        SVProgressHUD.dismiss()
                        if let jsonResponse = response {
                            if let parsedData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted){
                                do {
                                    let userDict = try JSONDecoder().decode(getMusicUpdateModel.self, from: parsedData ?? Data())
                                    let gg = userDict.code ?? 0
                                    print(gg, "✅ Decoded successfully")
                                    if userDict.code == 200 {
                                        self.getMusicData = userDict.data ?? [getMusicUpdateData]()
                                        self.observer?.updateMusicSuccess()
                                    }else if userDict.code == 401 || userDict.code == 403 {
                                        self.observer?.tokenNil()
                                    }else {
                                        NotificationAlert.notificationAlert(titles: userDict.message ?? "")
                                    }
                                    
                                } catch {
                                    print("❌ JSON Decoding failed:", error)
                                }
                                
                            }
                        }
                    }
                }else{
                    NotificationAlert.notificationAlert(titles: ConstantStringMsg.internetConnection)
                    
                }
            }
        }
    }
    
    //MARK: saveMusicApi---------------------------
    func saveSpotifyTrack(artist_name:String,track_url:String,track_name:String,track_image:UIImage){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking {
                    var dict = SpotifyTrackData()
                    dict.artist_name = artist_name
                    dict.track_url = track_url
                    dict.track_name = track_name
                    UserApiModel().saveMusicApi(model: dict,trackImage: track_image) { _, _ in
                        
                    }
                }
            }
        }
    }
    
}


struct getMusicUpdateModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [getMusicUpdateData]?
}

// MARK: - Datum
struct getMusicUpdateData: Codable {
    var userID, trackID, trackName, trackCensoredName: String?
    var trackNumber, trackCount: Int?
    var trackPrice: String?
    var trackTimeMillis: Int?
    var trackViewURL: String?
    var trackExplicitness, artistID, artistName: String?
    var artistViewURL: String?
    var collectionID, collectionName, collectionCensoredName, collectionArtistID: String?
    var collectionArtistName, collectionExplicitness, collectionPrice: String?
    var collectionViewURL: String?
    var artworkURL30, artworkURL60, artworkURL100: String?
    var country, currency: String?
    var discCount, discNumber: Int?
    var isStreamable: Bool?
    var kind: String?
    var previewURL: String?
    var primaryGenreName: String?
    var releaseDate: String?
    var wrapperType, timestamp: String?
    
    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case trackID = "track_id"
        case trackName = "track_name"
        case trackCensoredName = "track_censored_name"
        case trackNumber = "track_number"
        case trackCount = "track_count"
        case trackPrice = "track_price"
        case trackTimeMillis = "track_time_millis"
        case trackViewURL = "track_view_url"
        case trackExplicitness = "track_explicitness"
        case artistID = "artist_id"
        case artistName = "artist_name"
        case artistViewURL = "artist_view_url"
        case collectionID = "collection_id"
        case collectionName = "collection_name"
        case collectionCensoredName = "collection_censored_name"
        case collectionArtistID = "collection_artist_id"
        case collectionArtistName = "collection_artist_name"
        case collectionExplicitness = "collection_explicitness"
        case collectionPrice = "collection_price"
        case collectionViewURL = "collection_view_url"
        case artworkURL30 = "artwork_url_30"
        case artworkURL60 = "artwork_url_60"
        case artworkURL100 = "artwork_url_100"
        case country, currency
        case discCount = "disc_count"
        case discNumber = "disc_number"
        case isStreamable = "is_streamable"
        case kind
        case previewURL = "preview_url"
        case primaryGenreName = "primary_genre_name"
        case releaseDate = "release_date"
        case wrapperType = "wrapper_type"
        case timestamp
    }
}

//
//  SpotifyManagerSingelton.swift
//  Jarvis
//
//  Created by Dharmani Apps on 18/11/25.
//

import SpotifyiOS
import StoreKit
import UIKit
func isAppActive() -> Bool {
    return UIApplication.shared.applicationState == .active
}

class SpotifyManager: NSObject {
    static let shared = SpotifyManager()
    private let clientID = "d76baa6f3af541f896823b676be779f5"
    private let clientSecret = "08ba6eed61c94c33a951f2ecc386988a"
    private let redirectURI = URL(string: "jarvis-ios://spotify-login-callback")!
    private static let kAccessTokenKey = "access-token-key"
    private var currentPodcastSpeed: SPTAppRemotePodcastPlaybackSpeed?
    var playerState: SPTAppRemotePlayerState?
    var token:String?
    private var pendingActions: [(SPTAppRemotePlayerAPI) -> Void] = []
    private var isConnecting = false
    
    
    var defaultCallback: SPTAppRemoteCallback {
        return { [weak self] _, error in
            if let error {
                self?.displayError(error as NSError)
            }
        }
    }
    
    var spotifyTrackList = [Track]()
    var spotifyAllTrackList = [Track]()
    var spotifySearchedTrackList = [Track]()
    var recentPlayedTrack = [SpotifyTrackData]()
    
    var appRemote: SPTAppRemote?
    
    
    var accessToken: String? {
        get {
            UserDefaults.standard.string(forKey: SpotifyManager.kAccessTokenKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: SpotifyManager.kAccessTokenKey)
        }
    }
    
    func assignAppRemote() {
        let configuration = SPTConfiguration(clientID: self.clientID, redirectURL: self.redirectURI)
        
        let appRemote = SPTAppRemote(configuration: configuration, logLevel: .debug)
        
        // ALWAYS attach saved token
        if let token = self.accessToken {
            appRemote.connectionParameters.accessToken = token
        }
        
        appRemote.delegate = self
        self.appRemote = appRemote
    }
    
    func safeConnect(completion: @escaping (Bool) -> Void) {
        if self.appRemote == nil {
            self.assignAppRemote()
        }
        
        guard let appRemote = self.appRemote else {
            completion(false)
            return
        }
        
        if appRemote.isConnected {
            completion(true)
            return
        }
        
        guard let token = self.accessToken else {
            print("No token, need login")
            completion(false)
            return
        }
        
        appRemote.connectionParameters.accessToken = token
        
        self.pendingActions.append { _ in
            completion(true)
        }
        
        if !self.isConnecting {
            self.isConnecting = true
            appRemote.connect()
        }
    }
    
    func connect() {
        guard let appRemote = self.appRemote else { return }
        
        if appRemote.isConnected || isConnecting {
            print("Already connected/connecting")
            return
        }
        
        print("Connecting to Spotify...")
        isConnecting = true
        appRemote.connect()
    }

    func disconnect() {
        self.appRemote?.disconnect()
    }
    
    func ensureSpotifyIsActive(completion: @escaping () -> Void) {
        
        guard let appRemote = self.appRemote else {
            completion()
            return
        }
        
        if appRemote.isConnected {
            completion()
            return
        }
        
        appRemote.authorizeAndPlayURI("") { success in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                completion()
            }
        }
    }
    

    
    func playFromAI(songName: String,artistName:String) {
        
        
        self.fetchSpotifyAccessToken(clientID: self.clientID, clientSecret: self.clientSecret) { token in
            
            guard let token = token else {
                print("Token failed")
                return
            }
            
            self.searchSpotifyTracks(query: songName,artistName: artistName, accessToken: token, limit: 1) { response in
                
                guard let track = response?.tracks?.items?.first,
                      let uri = track.uri else {
                    print("No track found")
                    return
                }
                
                print("Playing:", track.name ?? "")
                
                DispatchQueue.main.async {
                    SpotifyManager.shared.linkedSpotiy(uri: uri)
                }
            }
        }
    }

    func initiateSpotifyLogin() {
        guard let appRemote = self.appRemote else { return }
        let scopes: [String] = [
            "app-remote-control",
            "user-modify-playback-state",
            "user-read-playback-state"
        ]
        
        appRemote.authorizeAndPlayURI("", asRadio: false, additionalScopes: scopes)
    }
    
    
    
    // MARK: Podcast Support
    
    private func updateInterfaceForPodcast(playerState: SPTAppRemotePlayerState) {
        self.getCurrentPodcastSpeed()
    }
    
    private func updatePodcastSpeed(speed: SPTAppRemotePodcastPlaybackSpeed) {
        self.currentPodcastSpeed = speed
    }
    
    func performPlayerAction(_ action: @escaping (SPTAppRemotePlayerAPI) -> Void) {
        DispatchQueue.main.async {
            if self.appRemote == nil {
                print("Creating AppRemote")
                self.assignAppRemote()
            }
            
            guard let appRemote = self.appRemote else { return }
            if let token = self.accessToken {
                appRemote.connectionParameters.accessToken = token
            }
            
            if appRemote.isConnected, let playerAPI = appRemote.playerAPI {
                print("Already connected → executing")
                action(playerAPI)
                return
            }
            
            print("Not connected → queue + connect")
            self.pendingActions.append(action)
            
            if !self.isConnecting {
                self.isConnecting = true
                appRemote.connect()
            }
        }
    }
    
    // MARK: - Player actions
    private func seekForward15Seconds() {
        self.appRemote?.playerAPI?.seekForward15Seconds(defaultCallback)
    }
    
    private func seekBackward15Seconds() {
        self.appRemote?.playerAPI?.seekBackward15Seconds(defaultCallback)
    }
    
    func skipNext() {
        performPlayerAction { playerAPI in
            playerAPI.skip(toNext: self.defaultCallback)
        }
    }

    func skipPrevious() {
        performPlayerAction { playerAPI in
            playerAPI.skip(toPrevious: self.defaultCallback)
        }
    }

    func startPlayback() {
        performPlayerAction { playerAPI in
            playerAPI.resume(self.defaultCallback)
        }
    }

    func pausePlayback() {
        performPlayerAction { playerAPI in
            playerAPI.pause(self.defaultCallback)
        }
    }

    private func playTrack(uri: String) {
        performPlayerAction { $0.play(uri, callback: self.defaultCallback) }
    }
    
    private func enqueueTrack(uri:String) {
        self.appRemote?.playerAPI?.enqueueTrackUri(uri, callback: defaultCallback)
    }
    
    private func toggleShuffle() {
        guard let playerState else { return }
        self.appRemote?.playerAPI?.setShuffle(!playerState.playbackOptions.isShuffling, callback: defaultCallback)
    }
    
    
    private func getCurrentPodcastSpeed() {
        self.appRemote?.playerAPI?.getCurrentPodcastPlaybackSpeed { speed, error in
            guard error == nil, let speed = speed as? SPTAppRemotePodcastPlaybackSpeed else { return }
            self.updatePodcastSpeed(speed: speed)
        }
    }
    
    private func playTrackWithIdentifier(_ identifier: String) {
        self.appRemote?.playerAPI?.play(identifier, callback: defaultCallback)
    }
    
    private func toggleRepeatMode() {
        guard let playerState else { return }
        let repeatMode: SPTAppRemotePlaybackOptionsRepeatMode = {
            switch playerState.playbackOptions.repeatMode {
            case .off: return .track
            case .track: return .context
            case .context: return .off
            default: return .off
            }
        }()
        
        self.appRemote?.playerAPI?.setRepeatMode(repeatMode, callback: defaultCallback)
    }
    
    func isSpotifyInstalled() -> Bool {
        guard let spotifyURL = URL(string: "spotify://") else {
            return false
        }
        return UIApplication.shared.canOpenURL(spotifyURL)
    }
    
    func linkedSpotiy(uri:String) {
        if self.isSpotifyInstalled() {
            if self.appRemote?.isConnected == false {
                self.appRemote?.authorizeAndPlayURI(uri) { success in
                    if !success {

                    }
                }
            }
            else{
                self.playTrack(uri: uri)
            }
        } else {
            self.presentAlert(title: "Error", message: "Looks like Spotify isn’t installed. Install the Spotify app to enjoy this feature.")
        }
    }
    
    func playSongFromURI(uri: String) {
        guard let appRemote = self.appRemote else {
            print("AppRemote not initialized")
            return
        }
        
        if !self.isSpotifyInstalled() {
            self.presentAlert(title: "Error", message: "Spotify is not installed")
            return
        }
        
        if appRemote.isConnected {
            appRemote.playerAPI?.play(uri, callback: defaultCallback)
        } else {
            appRemote.authorizeAndPlayURI(uri) { success in
                if !success {
                    print("Authorization failed")
                }
            }
        }
    }
    
    
//    private func displayError(_ error: NSError?) {
//        if let error {
//            self.presentAlert(title: "Error", message: error.description)
//        }
//    }
    
    private func displayError(_ error: NSError?) {
        guard let error = error else { return }
        
        print("Spotify Error:", error.localizedDescription)
        
        //  DO NOT show alert for connection errors
        if error.code == -2000 {
            print("⚠️ Ignoring stream error (normal Spotify behavior)")
            return
        }
        
        // Only show real errors (optional)
        // self.presentAlert(title: "Error", message: error.localizedDescription)
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
        self.topViewController()?.present(alert, animated: true, completion: nil)
    }
    
    func fetchSpotifyAccessToken(clientID: String,clientSecret: String,completion: @escaping (String?) -> Void) {
        let url = URL(string: "https://accounts.spotify.com/api/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "grant_type=client_credentials&client_id=\(clientID)&client_secret=\(clientSecret)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            guard
                let data = data,
                error == nil,
                let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                let token = json["access_token"] as? String
            else {
                completion(nil)
                return
            }
            completion(token)
        }.resume()
    }
    
    func searchSpotifyTracks(query: String,artistName: String = "",accessToken: String,limit: Int,completion: @escaping (SpotifySearchResponse?) -> Void
    ) {
        // 1. Create a focused search query using Spotify's field filters
        var refinedQuery = ""
        if artistName != "" && query != ""{
            refinedQuery = "track:\(query) artist:\(artistName)"
        }
        else  if artistName != "" && query == ""{
            refinedQuery = "artist:\(artistName)"
        }
        else{
            refinedQuery = "track:\(query)"
        }
        let encodedQuery = refinedQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        // 2. Official Spotify Search Endpoint with 'type' and 'limit' parameters
        let urlString = "https://api.spotify.com/v1/search?q=\(encodedQuery)&type=track&limit=\(limit)"
        print(urlString,"refinedQuery")
        print(accessToken,"accessToken")

        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            // Handle potential network errors
            if let error = error {
                print("Network error: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                completion(nil)
                return
            }
            
            do {
                let decoded = try JSONDecoder().decode(SpotifySearchResponse.self, from: data)
                completion(decoded)
            } catch {
                // This usually happens if the JSON structure doesn't match your Model
                print("Decoding error: \(error)")
                completion(nil)
            }
        }.resume()
    }
    
    func getSpotifyAPIAccess(){
        self.fetchSpotifyAccessToken(clientID: self.clientID,clientSecret: self.clientSecret) { token in
            guard let token = token else { return }
            self.token = token
            self.searchSpotifyTracks(query: "top songs", accessToken: token, limit: 5) { tracks in
                self.spotifyTrackList = tracks?.tracks?.items ?? []
                NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
            }
        }
    }
    
    func gettingAllSongs(){
        if let token = self.token{
            self.searchSpotifyTracks(query: "top songs", accessToken: token, limit: 10) { tracks in
                self.spotifyAllTrackList = tracks?.tracks?.items ?? []
                NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
            }
        }
        else{
            self.fetchSpotifyAccessToken(clientID: self.clientID,clientSecret: self.clientSecret) { token in
                guard let token = token else { return }
                self.token = token
                self.searchSpotifyTracks(query: "top songs", accessToken: token, limit: 10) { tracks in
                    self.spotifyAllTrackList = tracks?.tracks?.items ?? []
                    NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
                }
            }
        }
    }
    
    func searchSpotifySong(search:String){
        if let token = self.token{
            self.searchSpotifyTracks(query: search, accessToken: token, limit: 10) { tracks in
                self.spotifySearchedTrackList = tracks?.tracks?.items ?? []
                NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
            }
        }
        else{
            self.fetchSpotifyAccessToken(clientID: self.clientID,clientSecret: self.clientSecret) { token in
                guard let token = token else { return }
                self.token = token
                self.searchSpotifyTracks(query: search, accessToken: token, limit: 10) { tracks in
                    self.spotifySearchedTrackList = tracks?.tracks?.items ?? []
                    NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
                }
            }
        }
    }
    
    func getRecentPlayedSpotifyTrack(){
        NetworkMonitor.shared.checkInternetConnectivity { isInternetWorking in
            DispatchQueue.main.async {
                if isInternetWorking {
                    UserApiModel().getRecentPlayedTrackApiData(completion: { tracks, error in
                        if let data = tracks?["data"] as? [[String:Any]]{
                            if let data = try? JSONSerialization.data(withJSONObject: data as Any,options: []){
                                if let trackList = try? JSONDecoder().decode([SpotifyTrackData].self,from: data){
                                    self.recentPlayedTrack = trackList
                                    NotificationCenter.default.post(name: .spotifyTrackUpdated, object: nil)
                                }
                            }
                        }
                    })
                }
            }
        }
    }
}

// MARK: - SPTAppRemotePlayerStateDelegate
extension SpotifyManager: SPTAppRemotePlayerStateDelegate {
    func playerStateDidChange(_ playerState: SPTAppRemotePlayerState) {
        self.playerState = playerState
        if let topVC = self.topViewController() as? MusicPlayVC {
            topVC.getPlayerState()
        }
        else{
            if self.playerState?.isPaused == false{
                let vc = MusicPlayVC()
                vc.modalPresentationStyle = .overFullScreen
                self.topViewController()?.present(vc, animated: true)
            }
        }
    }
}


extension SpotifyManager:SPTAppRemoteDelegate{
    func appRemoteDidEstablishConnection(_ appRemote: SPTAppRemote) {
        self.appRemote = appRemote
        self.isConnecting = false
        self.appRemote?.playerAPI?.delegate = self
        self.appRemote?.playerAPI?.subscribe(toPlayerState: { result, error in
            if let error = error {
                print("Subscribe error:", error)
            } else {
                print("Subscribed to player state")
            }
        })
        
        if let playerAPI = appRemote.playerAPI {
            print("Executing \(pendingActions.count) pending actions")
            let actions = self.pendingActions
            self.pendingActions.removeAll()

            actions.forEach { action in
                action(playerAPI)
            }
        }
        
        if let topVC = self.topViewController() as? MusicPlayVC {
            topVC.getPlayerState()
        }
        else{
            if self.playerState?.isPaused == false{
                let vc = MusicPlayVC()
                vc.modalPresentationStyle = .overFullScreen
                self.topViewController()?.present(vc, animated: true)
            }
        }
    }
    
    func appRemote(_ appRemote: SPTAppRemote, didFailConnectionAttemptWithError error: Error?) {
        if let topVC = self.topViewController() as? MusicPlayVC {
            topVC.dismiss(animated: false)
        }
        isConnecting = false
        pendingActions.removeAll()
        print("didFailConnectionAttemptWithError")
    }
    
    func appRemote(_ appRemote: SPTAppRemote, didDisconnectWithError error: Error?) {
        print(" Disconnected from Spotify")
        isConnecting = false
    }
    
    
    func topViewController(base: UIViewController? = nil) -> UIViewController? {

        let baseVC: UIViewController? = {
            if let base = base {
                return base
            }

            return UIApplication.shared
                .connectedScenes
                .compactMap { ($0 as? UIWindowScene)?.keyWindow }
                .first?
                .rootViewController
        }()

        if let nav = baseVC as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }

        if let tab = baseVC as? UITabBarController {
            return topViewController(base: tab.selectedViewController)
        }

        if let presented = baseVC?.presentedViewController {
            return topViewController(base: presented)
        }

        return baseVC
    }
}

//
//  AppDelegate.swift
//  Jarvis
//
//  Created by dharmani on 10-03-2026.
//

import UIKit
import IQKeyboardManagerSwift
import HomeKit
import Speech
import AVFoundation
import SpotifyiOS
import NotificationCenter
import SVProgressHUD
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate,UNUserNotificationCenterDelegate {
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        sleep(1)
        SVProgressHUD.setDefaultMaskType(.custom)
        self.configureAudioSession()
        self.configureKeboard()
        FirebaseApp.configure()
        self.configureNotification(application: application)
        if let remoteNotification = launchOptions?[.remoteNotification] as? [String: AnyObject] {
            print("Launch from notification: \(remoteNotification)")
            if let data = remoteNotification["data"] as? [String: AnyObject] {
                self.checkFeedbackNotification(data: data)
            } else {
                self.checkFeedbackNotification(data: remoteNotification)
            }
        }
        
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                DispatchQueue.main.async {
                    application.registerForRemoteNotifications()
                }
            }
        }
        return true
    }
    
    
    
    func checkFeedbackNotification(data: [String: Any]) {
        print(data , "ChehckDaqta")
        UIApplication.shared.applicationIconBadgeNumber = 0
        //        let navigation = UINavigationController()
        let type = data["notificationType"] as? Int ?? 0
        print(type, data["notificationType"] as? Int ?? 0, "notificationType")
        
        //        switch type 
    }
    
    
    private func configureAudioSession() {
#if targetEnvironment(simulator)
        print("🎧 Skipping audio setup on Simulator — no mic available.")
        return
#endif
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord,
                                    mode: .default,
                                    options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            print("✅ Audio session configured for both mic + speaker.")
        } catch {
            print("❌ Audio session failed: \(error.localizedDescription)")
        }
    }
    
    
    private func configureKeboard() {
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.enableAutoToolbar = true
        IQKeyboardManager.shared.deepResponderAllowedContainerClasses = [UIScrollView.self, UIView.self, UITextField.self, UITextView.self, UIStackView.self]
    }
    // MARK: UISceneSession Lifecycle
    func configureNotification(application: UIApplication) {
        if #available(iOS 10.0, *) {
            let center = UNUserNotificationCenter.current()
            center.delegate = self
            center.requestAuthorization(options:[.badge, .alert, .sound]){ (granted, error) in }
        }else{
            UIApplication.shared.registerUserNotificationSettings(UIUserNotificationSettings(types: [.badge, .sound, .alert], categories: nil))
        }
        application.registerForRemoteNotifications()
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        
        defer { completionHandler() }
        let userInfo = response.notification.request.content.userInfo
        print("Notification payload: \(userInfo)")
        
        if let aps = userInfo["aps"] as? [String: Any],
           let data = aps["data"] as? [String: Any] {
            
            self.checkFeedbackNotification(data: data)
        } else {
            // Optional fallback: check if data is at top level
            if let data = userInfo["data"] as? [String: Any] {
                self.checkFeedbackNotification(data: data)
            } else {
                print("No valid data found in notification")
            }
        }
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        if let userInfo = notification.request.content.userInfo as? [String:Any]{
            //            print(userInfo,"!@#$@#$@#$#$@@#$@$##@$$@#1234")
            if let aps = userInfo["aps"] as? [String: Any],
               let data = aps["data"] as? [String: Any] {
                //                  self.checkFeedbackNotification(data: data)
            }
        }
        completionHandler([.alert, .sound, .badge])
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let deviceTokenString = deviceToken.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(deviceTokenString, forKey: "deviceToken")
        debugPrint("device token is \(deviceTokenString)")
        DataManager.deviceToken = deviceTokenString
        //        UserDefaults.standard.set(deviceTokenString, forKey: DefaultKeys.deviceToken)
    }
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    func application(_ app: UIApplication, open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        
        if let parameters = SpotifyManager.shared.appRemote?.authorizationParameters(from: url),
           let token = parameters[SPTAppRemoteAccessTokenKey] {
            
            SpotifyManager.shared.accessToken = token
            
            SpotifyManager.shared.appRemote?.connectionParameters.accessToken = token
            
            SpotifyManager.shared.connect()
            
            return true
        }
        
        return false
    }
    
//    func application(_ app: UIApplication,open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//      var handled: Bool
//
//      handled = GIDSignIn.sharedInstance.handle(url)
//      if handled {
//        return true
//      }
//
//      // Handle other custom URL types.
//
//      // If not handled by this app, return false.
//      return false
//    }
    
}


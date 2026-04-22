//
//  SceneDelegate.swift
//  Jarvis
//
//  Created by Dharmani Apps on 08/01/25.
//

import UIKit
import HomeKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate{
    
    var window: UIWindow?
    
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let _ = (scene as? UIWindowScene) else { return }
        SpotifyManager.shared.assignAppRemote()
        self.setRoot()
    }
    
    func setRoot() {
        if DataManager.token ?? "" != ""{
            HealthKitManager.shared.checkAuthorizationStatus { status in
                if status {
                    let rootVC = TabBarVC()
                    let rootNC = UINavigationController(rootViewController: rootVC)
                    rootNC.isNavigationBarHidden = true
                    self.window?.rootViewController = rootNC
                    self.window?.makeKeyAndVisible()
                } else {
                    let rootVC = HealthKitPermissionVC()
                    let rootNC = UINavigationController(rootViewController: rootVC)
                    rootNC.isNavigationBarHidden = true
                    self.window?.rootViewController = rootNC
                    self.window?.makeKeyAndVisible()
                }
            }
        } else {
            let rootVC = LoginVC()
            let rootNC = UINavigationController(rootViewController: rootVC)
            rootNC.isNavigationBarHidden = true
            self.window?.rootViewController = rootNC
            self.window?.makeKeyAndVisible()
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else {
            return
        }
        let parameters = SpotifyManager.shared.appRemote?.authorizationParameters(from: url)
        
        if let access_token = parameters?[SPTAppRemoteAccessTokenKey] {
            SpotifyManager.shared.appRemote?.connectionParameters.accessToken = access_token
            SpotifyManager.shared.accessToken = access_token
        } else if let errorDescription = parameters?[SPTAppRemoteErrorDescriptionKey] {
            let alert = UIAlertController(title: "Error!", message: errorDescription, preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.window?.rootViewController?.present(alert, animated: true, completion: nil)
        }
        else{
            
        }
    }
    

    
    func sceneDidBecomeActive(_ scene: UIScene) {
        self.connect()
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        self.disconnect()
    }
    
    func connect() {
        SpotifyManager.shared.appRemote?.connect()
    }
    
    func disconnect() {
        SpotifyManager.shared.appRemote?.disconnect()
    }
}

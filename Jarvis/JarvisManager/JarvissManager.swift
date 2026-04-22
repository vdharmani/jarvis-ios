



import Foundation
import Speech
import AVFoundation
import UIKit

protocol JarvisVoiceCommandDelegate: AnyObject {
    func didDetectJarvisCommand(_ command: String)
}

final class JarvisVoiceManager {
    
    static let shared = JarvisVoiceManager()

}
// MARK: - UIApplication Helper
extension UIApplication {
    class func topViewController(
        base: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.rootViewController
    ) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController {
            return topViewController(base: tab.selectedViewController)
        }
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        return base
    }
}

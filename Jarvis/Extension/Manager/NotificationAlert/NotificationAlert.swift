//
//  NotificationAlert.swift
//  SportCasnio
//
//  Created by dr mac on 23/2/24.



import Foundation
import BRYXBanner
class NotificationAlert {
    static func notificationAlert(titles:String){
        let banner = Banner(title: "Jarvis", subtitle: titles,image: UIImage(named: "AppIcon"), backgroundColor: #colorLiteral(red: 1, green: 0.9999999404, blue: 0.9999999404, alpha: 1))
        banner.dismissesOnTap = true
        banner.tintColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        banner.titleLabel.textColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        banner.textColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        banner.imageView.backgroundColor = .clear
        banner.imageView.cornerRadius = 3
        banner.imageView.image = UIImage(named: "AppIcon")
        banner.show(duration: 2.0)
    }
}
extension UIViewController {
    
    func isValidUsername(testStr:String) -> Bool{
        let emailRegEx = ".*[^A-Za-z].*"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: testStr)
    }
    
    func isValidEmail(testStr: String) -> Bool {
        let emailRegEx = "^(?!.*[._%+-]{2,})[A-Za-z0-9][A-Za-z0-9._%+-]*@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"

        let emailTest = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: testStr)
    }
    func isValidName(_ name: String) -> Bool {
        let regex = "^[A-Za-z ]+$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: name)
    }

    func isValidPassword(_ password: String) -> Bool {
        let passwordRegEx = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d)(?=.*[@$!%*?&#])[A-Za-z\\d@$!%*?&#]{6,20}$"
        let passwordTest = NSPredicate(format: "SELF MATCHES %@", passwordRegEx)
        return passwordTest.evaluate(with: password)
    }

    func isValidPhone(testStr: String) -> Bool {
        let phoneRegex = "^[0-9]{10,15}$" // Matches 10 to 15 digits
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phoneTest.evaluate(with: testStr)
    }
    var appDelegate: AppDelegate {
        return UIApplication.shared.delegate as! AppDelegate
    }
    
    var sceneDelegate: SceneDelegate? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let delegate = windowScene.delegate as? SceneDelegate else { return nil }
        return delegate
    }
    
    
}


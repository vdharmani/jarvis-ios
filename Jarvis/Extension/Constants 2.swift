//
//  Constants.swift
//  CullintonsCustomer
//
//  Created by Nitin Kumar on 30/03/18.
//  Copyright © 2018 Nitin Kumar. All rights reserved.
//

import UIKit

let SCREEN_SIZE = UIScreen.main.bounds
var statusBarStyle: UIStatusBarStyle = .lightContent

struct HEIGHT {
    
    static var window: UIWindow? {
        if #available(iOS 15, *) {
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                return scene.windows.first(where: {$0.isKeyWindow})
            } else {
                return nil
            }
        } else {
            return UIApplication.shared.windows.first(where: {$0.isKeyWindow})
        }
    }
    
    static var statusBarHeight: CGFloat {
        var statusBarHeight: CGFloat = 0
        if #available(iOS 13.0, *) {
            let window = HEIGHT.window
            statusBarHeight = window?.windowScene?.statusBarManager?.statusBarFrame.height ?? 0
        } else {
            statusBarHeight = UIApplication.shared.statusBarFrame.height
        }
        return statusBarHeight
    }
    static let errorMessageHeight: CGFloat = 43.0
    static let navigationHeight: CGFloat = 190 + Self.getTopInsetofSafeArea + Self.statusBarHeight
    
    static var getTopInsetofSafeArea: CGFloat {
        guard let topInset = Self.window?.safeAreaInsetsForAllOS.top else { return 0 }
        return topInset
    }
    
    static var getBottomInsetofSafeArea: CGFloat {
        let topInset = Self.window?.safeAreaInsetsForAllOS.bottom ?? 0
        return topInset
    }
    
}

extension UINib {
    convenience public init(nibName:String) {
        self.init(nibName: nibName, bundle: nil)
    }
    
}
extension UITableView{
    var scrollToBottom: Void {
         let section = self.numberOfSections-1
         let row = self.numberOfRows(inSection: section)-1
         let indexPath = IndexPath(row: row, section: section)
         print("indexpath is ******* \(indexPath)")
         guard section != -1 , row != -1 else {return}
         self.scrollToRow(at: indexPath, at: .none, animated: false)
     }
}

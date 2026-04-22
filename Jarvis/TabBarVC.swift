//
//  TabBarVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/01/25.
//

import UIKit

class TabBarVC: UITabBarController, UITabBarControllerDelegate {

    private var selectionIndicator: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        self.delegate = self
        tabBar.backgroundColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        UITabBar.appearance().barTintColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)
        UITabBar.appearance().tintColor = #colorLiteral(red: 0.8765557408, green: 0.1081647798, blue: 0.1445580423, alpha: 1)
        UITabBar.appearance().isTranslucent = false
        tabBar.layer.shadowOffset = CGSize(width: 0, height: 0)
//        tabBar.layer.shadowRadius = 2
//        tabBar.layer.shadowOpacity = 10
//        tabBar.layer.shadowColor = #colorLiteral(red: 0.6666666865, green: 0.6666666865, blue: 0.6666666865, alpha: 1)

        let homeVC = HomeVC()//HomeNoDataVC()//
        homeVC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(named: "UnselectedHome")?.withRenderingMode(.alwaysOriginal), selectedImage: UIImage(named: "SelectedHome")?.withRenderingMode(.alwaysOriginal))
        homeVC.tabBarItem.tag = 0

        let deviceVC = DeviceVC()
        deviceVC.tabBarItem = UITabBarItem(title: "Devices", image: UIImage(named: "UnselectedDevice")?.withRenderingMode(.alwaysOriginal), selectedImage: UIImage(named: "SelectedDevice")?.withRenderingMode(.alwaysOriginal))
        deviceVC.tabBarItem.tag = 1

        let profileVC = ProfileVC()
        profileVC.tabBarItem = UITabBarItem(title: "Profile", image: UIImage(named: "UnselectedProfile")?.withRenderingMode(.alwaysOriginal), selectedImage: UIImage(named: "SelectedProfile")?.withRenderingMode(.alwaysOriginal))
        profileVC.tabBarItem.tag = 2

        let viewControllers = [homeVC, deviceVC, profileVC]
        viewControllers.forEach { vc in
            vc.tabBarItem.imageInsets = UIEdgeInsets(top: 5, left: 0, bottom: -5, right: 0)
            UITabBarItem.appearance().titlePositionAdjustment = UIOffset(horizontal: 0, vertical: 0)
        }

        // Add View Controllers to Tab Bar
        self.viewControllers = viewControllers.map { vc in
            let nav = UINavigationController(rootViewController: vc)
            nav.navigationBar.isHidden = true
            return nav
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let tabBarHeight: CGFloat = 90
        let newFrame = CGRect(
            x: tabBar.frame.origin.x,
            y: view.frame.size.height - tabBarHeight,
            width: tabBar.frame.size.width,
            height: tabBarHeight
        )
        if tabBar.frame != newFrame {
            tabBar.frame = newFrame
        }
//        if tabBar.frame != newFrame {
//               tabBar.frame = newFrame
//           }

           // Add Grey Line Indicator (Height: 1)
           if view.viewWithTag(999) == nil { // Prevent adding duplicate lines
               let greyLine = UIView()
               greyLine.backgroundColor = UIColor.gray.withAlphaComponent(0.5)
               greyLine.frame = CGRect(x: 0, y: 0, width: tabBar.frame.width, height: 2)
               greyLine.tag = 999
               tabBar.addSubview(greyLine)
           }
        if selectionIndicator == nil {
            selectionIndicator = UIView()
            selectionIndicator?.backgroundColor = #colorLiteral(red: 0.8765557408, green: 0.1081647798, blue: 0.1445580423, alpha: 1)
            selectionIndicator?.frame = CGRect(x: 0, y: 0, width: 50, height: 4)

            // Apply rounded corners to bottom-left and bottom-right
            let path = UIBezierPath(
                roundedRect: selectionIndicator!.bounds,
                byRoundingCorners: [.bottomLeft, .bottomRight],
                cornerRadii: CGSize(width: 2, height:2)
            )
            let mask = CAShapeLayer()
            mask.path = path.cgPath
            selectionIndicator?.layer.mask = mask
            tabBar.addSubview(selectionIndicator!)
        }
        updateSelectionIndicator()
    }
    private func updateSelectionIndicator() {
        guard let items = tabBar.items, let selectedIndex = items.firstIndex(of: tabBar.selectedItem ?? items.first!) else { return }
        let tabWidth = tabBar.frame.width / CGFloat(items.count)
        let centerX = CGFloat(selectedIndex) * tabWidth + tabWidth / 2

        UIView.animate(withDuration: 0.3) {
            self.selectionIndicator?.center.x = centerX
        }
    }
    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        updateSelectionIndicator()
    }
}

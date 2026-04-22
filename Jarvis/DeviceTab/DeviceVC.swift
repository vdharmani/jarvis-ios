//
//  DeviceVC.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/01/25.
//

import UIKit
import HomeKit

class DeviceVC: UIViewController {
    @IBOutlet weak var deviceTbl: UITableView!

    private var homeManager: HMHomeManager?
    private var accessories: [HMAccessory] = []
    private let stackView = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.deviceTbl.delegate = self
        self.deviceTbl.dataSource = self
        self.deviceTbl.register(UINib(nibName: "DeviceTableViewCell", bundle: nil), forCellReuseIdentifier: "DeviceTableViewCell")

    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.homeManager = HMHomeManager()
        self.homeManager?.delegate = self
        self.authorizationStatus()
        
    }

}

extension DeviceVC:UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.accessories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DeviceTableViewCell", for: indexPath) as! DeviceTableViewCell
        let dict = self.accessories[indexPath.row]
        cell.deviceNameLbl.text = dict.name
        let roomName = dict.room?.name ?? "Unknown Room"
        let statusText = dict.isReachable ? "Online" : "Offline"
        let statusColor: UIColor = dict.isReachable ? .systemGreen : .systemRed

        let attributedText = NSMutableAttributedString(
            string: roomName + ", ",
            attributes: [
                .foregroundColor: cell.deviceLbl.textColor ,
                .font: cell.deviceLbl.font
            ]
        )

        let statusAttributed = NSAttributedString(
            string: statusText,
            attributes: [
                .foregroundColor: statusColor,
                .font: cell.deviceLbl.font
            ]
        )

        attributedText.append(statusAttributed)
        cell.deviceLbl.attributedText = attributedText
        cell.deviceImage.image = self.accessoryIcon(for: dict)

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = DeviceDetailsVC()
        vc.device = self.accessories[indexPath.row]
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}

func printAccessoryFeatures(_ accessory: HMAccessory) {
    print("Accessory: \(accessory.name)")
    for service in accessory.services {
        print("  Service: \(service.serviceType)")
        
        for characteristic in service.characteristics {
            print("    Characteristic: \(characteristic.characteristicType)")
            
            // Example: Detect if it supports ON/OFF
            if characteristic.characteristicType == HMCharacteristicTypePowerState {
                print("      ➤ Supports ON/OFF")
            } else if characteristic.characteristicType == HMCharacteristicTypeBrightness {
                print("      ➤ Supports Brightness")
            } else if characteristic.characteristicType == HMCharacteristicTypeHue {
                print("      ➤ Supports Color (Hue)")
            } else if characteristic.characteristicType == HMCharacteristicTypeSaturation {
                print("      ➤ Supports Color (Saturation)")
            } else if characteristic.characteristicType == HMCharacteristicTypeColorTemperature {
                print("      ➤ Supports Color Temperature")
            }
        }
    }
}


// MARK: - HMHomeManagerDelegate
extension DeviceVC: HMHomeManagerDelegate {
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        var allAccessories: [HMAccessory] = []
        
        if let status = self.homeManager?.authorizationStatus{
            
            if status.contains(.restricted) {
                DispatchQueue.main.async {
                    self.deviceTbl.setEmptyMessage("Home Access Required\nWe need HomeKit permission to show your connected devices. Please enable it in your device settings.")
                }
            } else {
                if manager.homes.isEmpty {
                    print("⚠️ No HomeKit homes found")
                }
                
                for home in manager.homes {
                    print(" Home: \(home.name)")
                    for accessory in home.accessories {
                        print("   ➤ Accessory: \(accessory.name)")
                        allAccessories.append(accessory)
                    }
                }
                self.accessories = allAccessories.filter({self.checkAccessoryType(for: $0) == true})
                
                print("Controllable accessories: \(self.accessories.map { $0.isReachable })")
                DispatchQueue.main.async {
                    if self.accessories.count > 0 {
                        self.deviceTbl.setEmptyMessage("")
                    }
                    else{
                        self.deviceTbl.setEmptyMessage("No Devices Found\nAdd accessories in the Home app to see them here.")
                    }
                    self.deviceTbl.reloadData()
                }
            }
        }
    }
    
    func accessoryIcon(for accessory: HMAccessory) -> UIImage? {
        for service in accessory.services {
            switch service.serviceType {

            case HMServiceTypeLightbulb:
                return UIImage(systemName: "lightbulb.fill")

            case HMServiceTypeHeaterCooler,
                 HMServiceTypeThermostat:
                return UIImage(systemName: "snowflake")

            case HMServiceTypeFan:
                return UIImage(systemName: "fanblades.fill")

            default:
                continue
            }
        }
        return UIImage(systemName: "questionmark.circle")
    }
    
    func checkAccessoryType(for accessory: HMAccessory) -> Bool? {
        for service in accessory.services {
            switch service.serviceType {

            case HMServiceTypeLightbulb:
                return true

            case HMServiceTypeHeaterCooler,
                 HMServiceTypeThermostat:
                return false

            case HMServiceTypeFan:
                return false

            default:
                return false
            }
        }
        return nil
    }
    
    
    // 2. This is the crucial method that fires when permissions change!
    func homeManager(_ manager: HMHomeManager, didUpdate status: HMHomeManagerAuthorizationStatus) {
        // Handle the specific authorization states
        self.authorizationStatus()
    }
    
    func authorizationStatus(){
        if self.homeManager?.authorizationStatus == .determined{
            self.deviceTbl.setEmptyMessage("Home Access Required\nWe need HomeKit permission to show your connected devices. Please enable it in your device settings.")
        }
    }
}


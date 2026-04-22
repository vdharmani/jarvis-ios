////
////  TuyaSmartVC.swift
////  Jarvis
////
////  Created by Dharmani Apps on 28/04/25.
////
import UIKit
import HomeKit
class TuyaSmartVC: UIViewController, HMHomeManagerDelegate, UITableViewDataSource, UITableViewDelegate {
    // MARK: - Properties
    let homeManager = HMHomeManager()
    var accessories: [HMAccessory] = []
    let tableView = UITableView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "HomeKit Devices"
        view.backgroundColor = .black
        homeManager.delegate = self
        setupTableView()
        checkHomeKitAuthorization()
        if homeManager.homes.isEmpty {
            print("⚠️⚠️ No homes configured yet⚠️⚠️")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        for accessory in accessories {
            accessory.delegate = nil
        }
    }
    
    // MARK: - Setup
    func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }
    
    func checkHomeKitAuthorization() {
        let status = homeManager.authorizationStatus
        
        if status.contains(.authorized) {
            print("✅ HomeKit authorization granted ✅")
        } else if status.contains(.restricted) {
            print("❌ HomeKit access restricted ❌")
            showAuthorizationAlert()
        } else if status.contains(.determined) {
            print("⚠️ HomeKit authorization status determined but not authorized⚠️")
            showAuthorizationAlert()
        } else {
            print("⚠️ Unknown HomeKit authorization status⚠️: \(status.rawValue)")
            showAuthorizationAlert()
        }
    }
        
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func showAuthorizationAlert() {
        let alert = UIAlertController(
            title: "HomeKit Access Required",
            message: "Please enable HomeKit access in Settings to control your smart devices.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "Go to Settings", style: .default, handler: { _ in
            if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                if UIApplication.shared.canOpenURL(appSettings) {
                    UIApplication.shared.open(appSettings, options: [:], completionHandler: nil)
                }
            }
        }))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - HomeManager Delegate
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        guard let primaryHome = manager.primaryHome else {
            print("❌ No primary home set up in Home app")
            let alert = UIAlertController(
                title: "No Primary Home",
                message: "Please set up a primary home in the Home app to use this feature.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        accessories = primaryHome.accessories
        print("✅ Found \(accessories.count) accessories✅")
        for accessory in accessories {
            print("Accessory: \(accessory.name)")
            accessory.delegate = self
        }
        updateAccessoryReachability()
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
    
    func updateAccessoryReachability() {
        for accessory in accessories {
            if accessory.isReachable {
                print("✅ \(accessory.name) is reachable✅")
            } else {
                print("⚠️ \(accessory.name) is not reachable⚠️")
            }
        }
    }
    let hh = HMAccessory()
    // MARK: - TableView DataSource & Delegate
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if accessories.isEmpty {
            tableView.setEmptyMessage("No accessories found.\nEnsure your Home is configured in the Home app.")
        } else {
            tableView.restore()
        }
        return accessories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        let accessory = accessories[indexPath.row]
        cell.textLabel?.text = accessory.name
        cell.textLabel?.textColor = .blue
        if accessory.services.contains(where: { $0.serviceType == HMServiceTypeLightbulb }) {
            cell.imageView?.image = UIImage(systemName: "lightbulb.fill")
        } else {
            cell.imageView?.image = nil
        }
        cell.detailTextLabel?.text = accessory.room?.name ?? "No Room Assigned"
        cell.detailTextLabel?.textColor = .blue
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let accessory = accessories[indexPath.row]
        showAccessoryDetails(for: accessory)
        controlAccessory(accessory: accessory)
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - HMAccessoryDelegate Extension
extension TuyaSmartVC: HMAccessoryDelegate {
    func accessory(_ accessory: HMAccessory, service: HMService, didUpdateValueFor characteristic: HMCharacteristic) {
        print("Characteristic updated for \(accessory.name): \(characteristic.characteristicType) = \(characteristic.value ?? "nil")")
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
}

// MARK: - Toggle Light Extension
extension TuyaSmartVC {
    func toggleLight(accessory: HMAccessory) {
        guard let lightService = accessory.services.first(where: { $0.serviceType == HMServiceTypeLightbulb }) else {
            print("❌ \(accessory.name) is not a lightbulb❌")
            return
        }
        guard let powerCharacteristic = lightService.characteristics.first(where: { $0.characteristicType == HMCharacteristicTypePowerState }) else {
            print("❌ \(accessory.name) does not support power state❌")
            return
        }
        powerCharacteristic.readValue { error in
            if let error = error {
                print("❌ Failed to read power state: \(error.localizedDescription)❌")
                return
            }
            let currentValue = powerCharacteristic.value as? Bool ?? false
            let newValue = !currentValue
            powerCharacteristic.writeValue(newValue) { error in
                if let error = error {
                    print("❌ Failed to write value: \(error.localizedDescription)❌")
                } else {
                    print("✅ \(accessory.name) turned \(newValue ? "ON" : "OFF")✅")
                }
            }
        }
    }
}

extension TuyaSmartVC {
    func showAccessoryDetails(for accessory: HMAccessory) {
        let alert = UIAlertController(title: accessory.name, message: nil, preferredStyle: .alert)
        if let lightService = accessory.services.first(where: { $0.serviceType == HMServiceTypeLightbulb }),
           let powerCharacteristic = lightService.characteristics.first(where: { $0.characteristicType == HMCharacteristicTypePowerState }) {
            let isOn = powerCharacteristic.value as? Bool ?? false
            alert.message = "Status: \(isOn ? "ON" : "OFF")\nReachable: \(accessory.isReachable ? "Yes" : "No")"
        } else {
            alert.message = "No detailed info available"
        }
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    func performHomeKitOperation(_ operation: @escaping () -> Void, completion: @escaping (Error?) -> Void) {
        operation()
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
            completion(nil)
        }
    }
    
    func controlAccessory(accessory: HMAccessory) {
        guard let lightService = accessory.services.first(where: { $0.serviceType == HMServiceTypeLightbulb }) else {
            print("❌ \(accessory.name) is not a lightbulb❌")
            return
        }
        performHomeKitOperation {
            if let powerCharacteristic = lightService.characteristics.first(where: { $0.characteristicType == HMCharacteristicTypePowerState }) {
                powerCharacteristic.readValue { error in
                    if let error = error {
                        print("❌ Failed to read power state: \(error.localizedDescription)❌")
                        return
                    }
                    let currentValue = powerCharacteristic.value as? Bool ?? false
                    let newValue = !currentValue
                    powerCharacteristic.writeValue(newValue) { error in
                        if let error = error {
                            print("❌ Failed to write value: \(error.localizedDescription)❌")
                        } else {
                            print("✅ \(accessory.name) turned \(newValue ? "ON" : "OFF")✅")
                        }
                    }
                }
            }
            if let brightnessCharacteristic = lightService.characteristics.first(where: { $0.characteristicType == HMCharacteristicTypeBrightness }) {
                let currentBrightness = brightnessCharacteristic.value as? Int ?? 50
                let newBrightness = min(max(currentBrightness + 25, 0), 100)
                brightnessCharacteristic.writeValue(newBrightness) { error in
                    if let error = error {
                        print("❌ Failed to adjust brightness: \(error.localizedDescription)❌")
                    } else {
                        print("✅ \(accessory.name) brightness set to✅ \(newBrightness)%")
                    }
                }
            }
        } completion: { error in
            if let error = error {
                print("❌ HomeKit operation failed:❌ \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.showAuthorizationAlert()
                }
            }
        }
    }
}

// MARK: - UITableView Extension for Empty State
extension UITableView {
    func setEmptyMessage(_ message: String) {
        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = .white
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = UIFont.systemFont(ofSize: 17)
        messageLabel.sizeToFit()
        self.backgroundView = messageLabel
        self.separatorStyle = .none
    }
    
    func restore() {
        self.backgroundView = nil
        self.separatorStyle = .singleLine
    }
}

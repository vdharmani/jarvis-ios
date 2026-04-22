//
//  DeviceDetailsVC.swift
//  Jarvis
//
//  Created by dharmani on 15/11/1947 Saka.
//

import UIKit
import HomeKit

class DeviceDetailsVC: UIViewController {
    
    
    @IBOutlet weak var powerSwitch: UISwitch!
    @IBOutlet weak var deviceNameLbl: UILabel!
    @IBOutlet weak var colorView: UIView!
    @IBOutlet weak var powerLbl: UILabel!
    @IBOutlet weak var colorPickerView: ColorWheelView!
    @IBOutlet weak var lightView: LightGlowView!
    @IBOutlet weak var lightImage: UIImageView!
    
    
    var searchBlock: DispatchWorkItem?
    var device:HMAccessory?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let device = self.device else { return }
        device.delegate = self
        
        setupUI(device: device)
        setupColorPicker(device: device)
        loadInitialState(device: device)
        
//        self.colorPickerView.onColorChange = { color in
//            self.searchBlock?.cancel()
//            self.searchBlock = DispatchWorkItem {
//                if let image = UIImage(named: "light_blub")?.withRenderingMode(.alwaysTemplate) {
//                    self.lightImage.image = image
//                    self.lightImage.tintColor = color
//                }
//                
//                self.lightView.updateColor(color)
//                self.setDeviceColor(accessory: device, color: color)
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: self.searchBlock!)
//        }
//        
//        self.deviceNameLbl.text = device.name
//        self.view.backgroundColor = .black
//        if self.device?.isReachable == true{
//            self.colorView.isHidden = true
//            self.powerSwitch.isHidden = false
//            self.powerLbl.text = "Power"
//            self.powerLbl.textColor = .white
//            self.isDeviceOn(device) { status in
//                self.lightView.isHidden = status == false
//                self.powerSwitch.isOn = status ?? false
//                self.lightImage.isHidden = status == false
//                self.colorView.isHidden = status == false
//            }
//        }
//        else{
//            self.lightView.isHidden = true
//            self.powerLbl.text = "Offline"
//            self.powerLbl.textColor = .red
//            self.powerSwitch.isHidden = true
//            self.colorView.isHidden = true
//            self.lightImage.isHidden = true
//        }
//        self.getDeviceColor(accessory: device) { color in
//            if color != nil{
//                if let image = UIImage(named: "light_blub")?.withRenderingMode(.alwaysTemplate) {
//                    self.lightImage.image = image
//                    self.lightImage.tintColor = color
//                }
//                self.lightView.updateColor(color!)
//            }
//        }
//        
//        // Set corner radius
//        self.colorView.layer.cornerRadius = 20
//        
//        // Round only top corners
//        self.colorView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
//        
//        // Optional: clip subviews to respect corners
//        self.colorView.clipsToBounds = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        device?.delegate = self
    }
    
    func setupUI(device: HMAccessory) {
        deviceNameLbl.text = device.name
        view.backgroundColor = .black

        colorView.layer.cornerRadius = 20
        colorView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        colorView.clipsToBounds = true

        if device.isReachable {
            powerSwitch.isHidden = false
            powerLbl.text = "Power"
            powerLbl.textColor = .white
        } else {
            powerSwitch.isHidden = true
            colorView.isHidden = true
            lightView.isHidden = true
            lightImage.isHidden = true
            powerLbl.text = "Offline"
            powerLbl.textColor = .red
        }
    }

    // MARK: Color Picker
    func setupColorPicker(device: HMAccessory) {
        colorPickerView.onColorChange = { [weak self] color in
            guard let self = self else { return }

            self.searchBlock?.cancel()
            
            self.searchBlock = DispatchWorkItem {
                if let hsb = color.toHSB() {
                    HomeKitManager.shared.setColor(hue: hsb.hue,saturation: hsb.saturation,brightness: hsb.brightness)
                }
                self.updateUI(color: color)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: self.searchBlock!)
        }
    }

    // MARK: Initial State
    func loadInitialState(device: HMAccessory) {
        isDeviceOn(device) { [weak self] status in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.powerSwitch.isOn = status ?? false
                self.updateVisibility(isOn: status ?? false)
            }
        }

        getDeviceColor(accessory: device) { [weak self] color in
            guard let self = self, let color = color else { return }

            DispatchQueue.main.async {
                self.updateUI(color: color)
            }
        }
    }
    
    func refreshColorFromDevice() {
        guard let device = device else { return }
        getDeviceColor(accessory: device) { [weak self] color in
            guard let self = self, let color = color else { return }
            DispatchQueue.main.async {
                self.updateUI(color: color)
            }
        }
    }
    
    // MARK: UI Update
    func updateUI(color: UIColor) {
        if let image = UIImage(named: "light_blub")?.withRenderingMode(.alwaysTemplate) {
            lightImage.image = image
            lightImage.tintColor = color
        }
        lightView.updateColor(color)
    }

    func updateVisibility(isOn: Bool) {
        lightImage.isHidden = !isOn
        lightView.isHidden = !isOn
        colorView.isHidden = !isOn
    }
    
    func colorCharacteristics(for accessory: HMAccessory) -> (
        hue: HMCharacteristic?,
        saturation: HMCharacteristic?,
        brightness: HMCharacteristic?
    ) {
        var hueChar: HMCharacteristic?
        var saturationChar: HMCharacteristic?
        var brightnessChar: HMCharacteristic?
        
        for service in accessory.services {
            for characteristic in service.characteristics {
                switch characteristic.characteristicType {
                case HMCharacteristicTypeHue:
                    hueChar = characteristic
                case HMCharacteristicTypeSaturation:
                    saturationChar = characteristic
                case HMCharacteristicTypeBrightness:
                    brightnessChar = characteristic
                default:
                    break
                }
            }
        }
        
        return (hueChar, saturationChar, brightnessChar)
    }
    
    func getDeviceColor(
        accessory: HMAccessory,
        completion: @escaping (UIColor?) -> Void
    ) {
        guard accessory.isReachable else {
            completion(nil)
            return
        }
        
        let chars = self.colorCharacteristics(for: accessory)
        
        guard
            let hueChar = chars.hue,
            let satChar = chars.saturation
        else {
            completion(nil)
            return
        }
        
        let group = DispatchGroup()
        
        var hue: Float?
        var saturation: Float?
        var brightness: Float = 100 // default if not supported
        
        group.enter()
        hueChar.readValue { _ in
            if let value = hueChar.value as? Float {
                hue = value
            }
            group.leave()
        }
        
        group.enter()
        satChar.readValue { _ in
            if let value = satChar.value as? Float {
                saturation = value
            }
            group.leave()
        }
        
        if let briChar = chars.brightness {
            group.enter()
            briChar.readValue { _ in
                if let value = briChar.value as? Float {
                    brightness = value
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            guard let h = hue, let s = saturation else {
                completion(nil)
                return
            }
            
            let color = UIColor(
                hue: CGFloat(h / 360.0),
                saturation: CGFloat(s / 100.0),
                brightness: CGFloat(brightness / 100.0),
                alpha: 1.0
            )
            
            completion(color)
        }
    }
    
    
    
    func setDeviceColor(accessory: HMAccessory, color: UIColor) {
        guard accessory.isReachable else { return }
        
        guard let hsb = color.toHSB() else { return }
        
        let chars = self.colorCharacteristics(for: accessory)
        
        chars.hue?.writeValue(hsb.hue) { error in
            if let error = error {
                print("Hue error:", error.localizedDescription)
            }
        }
        
        chars.saturation?.writeValue(hsb.saturation) { error in
            if let error = error {
                print("Saturation error:", error.localizedDescription)
            }
        }
        
        chars.brightness?.writeValue(hsb.brightness) { error in
            if let error = error {
                print("Brightness error:", error.localizedDescription)
            }
        }
    }
    
    
    func isDeviceOn(_ accessory: HMAccessory, completion: @escaping (Bool?) -> Void) {
        guard let powerChar = self.powerCharacteristic(for: accessory) else {
            completion(nil)
            return
        }
        
        powerChar.readValue { error in
            if let error = error {
                print("Error reading power state:", error)
                completion(nil)
                return
            }
            
            if let isOn = powerChar.value as? Bool {
                completion(isOn)
            } else {
                completion(nil)
            }
        }
    }
    
    func powerCharacteristic(for accessory: HMAccessory) -> HMCharacteristic? {
        for service in accessory.services {
            for characteristic in service.characteristics {
                if characteristic.characteristicType == HMCharacteristicTypePowerState {
                    return characteristic
                }
            }
        }
        return nil
    }
    
    func setDevicePower(
        accessory: HMAccessory,
        turnOn: Bool,
        completion: ((Error?) -> Void)? = nil
    ) {
        guard accessory.isReachable else {
            completion?(NSError(
                domain: "HomeKit",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Device not reachable"]
            ))
            return
        }
        
        guard let powerChar = powerCharacteristic(for: accessory) else {
            completion?(NSError(
                domain: "HomeKit",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Power characteristic not found"]
            ))
            return
        }
        
        powerChar.writeValue(turnOn) { error in
            completion?(error)
        }
    }
    
    
    
    @IBAction func backBtnAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func powerSwitchAction(_ sender: UISwitch) {
        HomeKitManager.shared.setPower(sender.isOn)
        
//        guard let device = self.device else { return }
//        
//        setDevicePower(accessory: device, turnOn: sender.isOn) { error in
//            DispatchQueue.main.async {
//                if let error = error {
//                    sender.setOn(!sender.isOn, animated: true)
//                    print("Failed to change power:", error.localizedDescription)
//                }
//                self.lightImage.isHidden = sender.isOn == false
//                self.lightView.isHidden = sender.isOn == false
//                self.colorView.isHidden = sender.isOn == false
//
//            }
//        }
    }
}

extension DeviceDetailsVC: HMAccessoryDelegate {
    func accessory(_ accessory: HMAccessory, service: HMService, didUpdateValueFor characteristic: HMCharacteristic) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            switch characteristic.characteristicType {
                
            case HMCharacteristicTypePowerState:
                if let isOn = characteristic.value as? Bool {
                    self.powerSwitch.isOn = isOn
                    self.updateVisibility(isOn: isOn)
                }
                
            case HMCharacteristicTypeHue,
                HMCharacteristicTypeSaturation,
            HMCharacteristicTypeBrightness:
                
                self.refreshColorFromDevice()
                
            default:
                break
            }
        }
    }
    
}

//
//  HomeKitManager.swift
//  Jarvis
//
//  Created by apple on 31/03/26.
//

import Foundation
import HomeKit

final class HomeKitManager: NSObject, HMHomeManagerDelegate {
    
    static let shared = HomeKitManager()
    
    private let homeManager = HMHomeManager()
    private var primaryHome: HMHome?
    
    private var isReady = false
    private var pendingActions: [() -> Void] = []
    
    private override init() {
        super.init()
        homeManager.delegate = self
    }
    
    // MARK: HomeKit Ready
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        self.primaryHome = manager.primaryHome
        self.isReady = true
        print("HomeKit Ready")
        
        pendingActions.forEach { $0() }
        pendingActions.removeAll()
    }
    
    // MARK: Wait for HomeKit
    private func executeWhenReady(_ action: @escaping () -> Void) {
        if isReady {
            action()
        } else {
            print("Waiting for HomeKit...")
            pendingActions.append(action)
        }
    }
    
    // MARK: Get Light
    private func getLightAccessory() -> HMAccessory? {
        return primaryHome?.accessories.first(where: {
            $0.services.contains(where: { $0.serviceType == HMServiceTypeLightbulb })
        })
    }
    
    private func getAccessory(match: String) -> HMAccessory? {
        guard let accessories = primaryHome?.accessories else { return nil }
        return accessories.first(where: { accessory in
            let name = accessory.name.lowercased()
            let brandMatch: Bool = {
                return name.contains(match.lowercased())

            }()
            let locationMatch: Bool = {
                return name.contains(match.lowercased())
            }()
            return brandMatch && locationMatch
        })
    }
    
    // MARK: POWER
    func setPower(_ isOn: Bool) {
        executeWhenReady {
            guard let accessory = self.getLightAccessory() else {
                print("No accessory found")
                return
            }
            
            for service in accessory.services {
                for char in service.characteristics {
                    if char.characteristicType == HMCharacteristicTypePowerState {
                        char.writeValue(isOn) { error in
                            if let error = error {
                                print("Power error:", error.localizedDescription)
                            } else {
                                print("Power updated:", isOn)
                            }
                        }
                    }
                }
            }
        }
    }
    
    func setPower(_ isOn: Bool, match: String) {
        executeWhenReady {
            guard let accessory = self.getAccessory(match: match) else {
                print("No accessory found for match:", match)
                return
            }
            
            for service in accessory.services {
                for char in service.characteristics {
                    if char.characteristicType == HMCharacteristicTypePowerState {
                        char.writeValue(isOn) { error in
                            if let error = error {
                                print("Power error:", error.localizedDescription)
                            } else {
                                print("Power updated:", isOn, "→", accessory.name)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: COLOR
    func setColor(hue: Float, saturation: Float, brightness: Float) {
        executeWhenReady {
            guard let accessory = self.getLightAccessory() else {
                print("No accessory found")
                return
            }
            for service in accessory.services {
                for char in service.characteristics {
                    switch char.characteristicType {
                    case HMCharacteristicTypeHue:
                        self.write(char, value: hue)
                        
                    case HMCharacteristicTypeSaturation:
                        self.write(char, value: saturation)
                        
                    case HMCharacteristicTypeBrightness:
                        self.write(char, value: brightness)
                        
                    default:
                        break
                    }
                }
            }
            
            print("Color updated")
        }
    }
    
    func setColor(color:UIColor, match: String) {
        executeWhenReady {
            guard let accessory = self.getAccessory(match: match) else {
                print("No accessory found")
                return
            }
            
            if let hsb = color.toHSB() {
                for service in accessory.services {
                    for char in service.characteristics {
                        switch char.characteristicType {
                        case HMCharacteristicTypeHue:
                            self.setColor(hue: hsb.hue,saturation: hsb.saturation,brightness: hsb.brightness)
                            
                        case HMCharacteristicTypeSaturation:
                            self.setColor(hue: hsb.hue,saturation: hsb.saturation,brightness: hsb.brightness)

                        case HMCharacteristicTypeBrightness:
                            self.setColor(hue: hsb.hue,saturation: hsb.saturation,brightness: hsb.brightness)

                        default:
                            break
                        }
                    }
                }
            }
            

            
            print("Color updated →", accessory.name)
        }
    }
    
    private func write(_ char: HMCharacteristic, value: Any) {
        char.writeValue(value) { error in
            if let error = error {
                print("Error:", error.localizedDescription)
            }
        }
    }
}


struct DeviceParser {
    struct DeviceMatch {
        let brand: String?
        let location: String?
    }
    
    static func parse(from text: String) -> DeviceMatch {
        let lower = text.lowercased()
        let brands = ["philips","wipro","mi","syska","havells","ge","tplink","yeelight"]
        let locations = ["bedroom","living room","kitchen","hall","office","bathroom","lamp","light"]
        
        let foundBrand = brands.first(where: { lower.contains($0) })
        let foundLocation = locations.first(where: { lower.contains($0) })
        return DeviceMatch(brand: foundBrand, location: foundLocation)
    }
}

//
//  LocationManager.swift
//  Jarvis
//
//  Created by Dharmani Apps on 05/04/25.
//

import Foundation
import CoreLocation


class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var onLocationFix: ((CLLocation) -> Void)?

    override init() {
        super.init()

    }
    
    func getLocation(){
        self.manager.delegate = self
        self.manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        self.manager.requestWhenInUseAuthorization()
        self.manager.requestLocation()
        self.manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.first {
            onLocationFix?(location)
            manager.stopUpdatingLocation() // one-time location

        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Failed to get location: \(error)")
    }
}

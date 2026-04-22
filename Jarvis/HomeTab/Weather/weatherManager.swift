//
//  File.swift
//  Jarvis
//
//  Created by Dharmani Apps on 05/04/25.
//

import Foundation
import WeatherKit
import CoreLocation


class WeatherManager {
    static let shared = WeatherManager()
    private let weatherService = WeatherService.shared
    let locationManager = LocationManager()
    var todayArray: [HourWeather] = []
    var weeklyReport: [DayWeather] = []
    var systemImageName:String = ""
    var cityName:String = ""
    var countryName:String = ""
    var temperature:String = ""
    var weater:String = ""
    var humidity:String = ""
    var UV:String = ""
    var wind:String = ""
    var pressure:String = ""
    
    func getLocation(){
        self.locationManager.getLocation()
        self.locationManager.onLocationFix = { [weak self] location in
            guard let self = self else { return }
            Task {
                await self.loadWeather(for: location)
            }
        }
    }
    
    func loadWeather(for location: CLLocation) async {
        do {
            // current
            let current = try await WeatherManager.shared.getCurrentWeather(for: location)
            self.temperature = "\(Int(current.temperature.value))°"
            self.weater = current.condition.description.capitalized
            self.humidity = "\(Int(current.humidity * 100))%"
            self.UV = "\(Int(current.uvIndex.value))"
            self.wind = "\(Int(current.wind.speed.value)) km/h"
            self.pressure = "\(Int(current.pressure.value)) hPa"
            self.getCityName(from: location)
            self.updateWeatherIcon(for: current.condition)
            NotificationCenter.default.post(name: .weatherUpdated, object: nil)
            self.todayArray = try await WeatherManager.shared.getTodayForecast(for: location)
            self.weeklyReport = try await WeatherManager.shared.get7DayForecast(for: location)
            NotificationCenter.default.post(name: .weatherUpdated, object: nil)
        } catch {
            print("Error loading weather: \(error.localizedDescription)")
        }
    }
    
    // 7-day forecast (actually 10 days available)
    func get7DayForecast(for location: CLLocation) async throws -> [DayWeather] {
        let weather = try await self.weatherService.weather(for: location)
        let forecast = Array(weather.dailyForecast.prefix(7)) // only 7 days
        return forecast
    }
    
    // hourly forecast for today
    func getTodayForecast(for location: CLLocation) async throws -> [HourWeather] {
        let weather = try await self.weatherService.weather(for: location)
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let todayHours = weather.hourlyForecast.filter { $0.date >= today && $0.date < tomorrow }
        return todayHours
    }
    
    func getCurrentWeather(for location: CLLocation) async throws -> CurrentWeather {
        let weather = try await self.weatherService.weather(for: location)
        return weather.currentWeather
    }
    
    func updateWeatherIcon(for condition: WeatherCondition) {
        var systemImageName = "cloud" // Default
        
        switch condition {
        case .clear:
            systemImageName = "sun.max.fill"
        case .mostlyClear, .partlyCloudy:
            systemImageName = "cloud.sun.fill"
        case .cloudy:
            systemImageName = "cloud.fill"
        case .foggy:
            systemImageName = "cloud.fog.fill"
        case .rain:
            systemImageName = "cloud.rain.fill"
        case .heavyRain:
            systemImageName = "cloud.heavyrain.fill"
        case .thunderstorms:
            systemImageName = "cloud.bolt.rain.fill"
        case .snow:
            systemImageName = "snowflake"
        case .blizzard:
            systemImageName = "wind.snow"
        case .windy:
            systemImageName = "wind"
        default:
            systemImageName = "cloud"
        }
        
        DispatchQueue.main.async {
            self.systemImageName = systemImageName
        }
    }
    
    func getCityName(from location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let self = self else { return }
            if let error = error {
                print("Reverse geocoding failed: \(error.localizedDescription)")
                return
            }
            
            if let placemark = placemarks?.first {
                // Prefer locality (city), fallback to administrativeArea (state)
                let city = placemark.locality ?? placemark.administrativeArea ?? "Unknown"
                let country = placemark.country ?? ""
                DispatchQueue.main.async {
                    self.cityName = city
                    self.countryName = country
                    NotificationCenter.default.post(name: .weatherUpdated, object: nil)
                }
            }
        }
    }
}



//
//  HealthKitManager.swift
//  Jarvis
//
//  Created by dharmani on 27/01/26.
//

import HealthKit

final class HealthKitManager {
    
    static let shared = HealthKitManager()
    
    private let healthStore = HKHealthStore()
    
    var step:Int = 0
    var waterIntake:Int = 0
    var calorie:Int = 0
    var sleepHour:Int = 0
    var weight:Int = 0
    
    var BPM:Int = 0
    
    
    // MARK: - Authorization State
    
    func isHealthKitAvailable() -> Bool {
        return HKHealthStore.isHealthDataAvailable()
    }
    
    var fitnessVM:FitnessVM =  FitnessVM()
    
    
    
    // MARK: - Authorization
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard self.isHealthKitAvailable() else {
            completion(false)
            return
        }
        
        guard
            let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount),
            let waterType = HKQuantityType.quantityType(forIdentifier: .dietaryWater),
            let calorieConsumedType = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed),
            let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass),
            let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate),
            let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)
        else {
            completion(false)
            return
        }
        
        let readTypes: Set<HKObjectType> = [
            stepType,
            waterType,
            calorieConsumedType,
            weightType,
            heartRateType,
            sleepType
        ]
        
        let writeTypes: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            stepType,
            waterType,
            calorieConsumedType,
            weightType,
            heartRateType,
            sleepType
        ]
        
        self.healthStore.requestAuthorization(toShare: writeTypes, read: readTypes) { success, error in
            if let error = error {
                NotificationAlert.notificationAlert(titles: error.localizedDescription)
                
                print("HealthKit Authorization Error: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    func updateData(){
        let todayDate = Date.getFormattedDate()
        let timeStamp = "\(Int(Date().timeIntervalSince1970))"
        self.getAllDetails { stepCount, waterCount, calCount, weight, heartRate, sleepCount in
            self.step = stepCount
            self.waterIntake = waterCount
            self.calorie = calCount
            self.BPM = heartRate
            self.sleepHour = sleepCount
            self.weight = weight
            if self.isStepCountAuthorized(){
                self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "0", value: "\(stepCount)", epoch_Time: timeStamp, date: todayDate, type_Id: "1")
            }
            
            if self.isBodyMassAuthorized(){
                if weight > 0{
                    self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "3", value: "\(weight)", epoch_Time: timeStamp, date: todayDate, type_Id: "4")
                }
            }
            
            if self.isHeartRateAuthorized(){
                self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "5", value: "\(heartRate)", epoch_Time: timeStamp, date: todayDate, type_Id: "4")
            }
            
            if self.isDietaryWaterAuthorized(){
                self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "1", value: "\(waterCount)", epoch_Time: timeStamp, date: todayDate, type_Id: "2")
            }
            
            if self.isSleepAnalysisAuthorized(){
                self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "5", value: "\(sleepCount)", epoch_Time: timeStamp, date: todayDate, type_Id: "6")
            }
            
            if self.isDietaryEnergyConsumedAuthorized(){
                self.fitnessVM.setCurrentValueForGoalByTypeApi(type: "2", value: "\(calCount)", epoch_Time: timeStamp, date: todayDate, type_Id: "3")
            }
        }
    }
    
    func checkAuthorizationStatus(completion: @escaping (Bool) -> Void) {
        
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(true)
            return
        }
        
        guard
            let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)
        else {
            completion(true)
            return
        }
        
        
        
        // Check authorization for EACH type
        let status = healthStore.authorizationStatus(for: stepType)
        
        switch status {
        case .sharingAuthorized:
            completion(true)
            return
        case .sharingDenied:
            completion(true)
            return
        case .notDetermined:
            completion(false)
            return
        @unknown default:
            completion(true)
            return
        }
    }
    
    
    func getAllDetails(completion: @escaping (Int,Int,Int,Int,Int,Int) -> Void){
        self.fetchStepCount { stepCount in
            self.fetchWaterIntake { waterIntakeCount in
                self.fetchCaloriesConsumed { caloriesCount in
                    self.fetchLatestWeight { weight in
                        self.fetchLatestHeartRate { heartRate in
                            self.fetchTotalSleepHours { totalSleepHours in
                                completion(Int(stepCount),Int(waterIntakeCount),Int(caloriesCount),Int(weight),Int(heartRate),Int(totalSleepHours))
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Predicates
    
    private func todayPredicate() -> NSPredicate {
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        return HKQuery.predicateForSamples(
            withStart: start,
            end: now,
            options: .strictStartDate
        )
    }
    
    private func last24HoursPredicate() -> NSPredicate {
        let end = Date()
        guard let start = Calendar.current.date(byAdding: .day, value: -1, to: end) else {
            return NSPredicate(value: false)
        }
        
        return HKQuery.predicateForSamples(
            withStart: start,
            end: end,
            options: .strictEndDate
        )
    }
    
    // MARK: - Steps
    
    func fetchStepCount(completion: @escaping (Double) -> Void) {
        guard
            self.isHealthKitAvailable(),
            let type = HKQuantityType.quantityType(forIdentifier: .stepCount)
        else {
            completion(0)
            return
        }
        
        let query = HKStatisticsQuery(
            quantityType: type,
            quantitySamplePredicate: self.todayPredicate(),
            options: .cumulativeSum
        ) { _, result, error in
            let steps = result?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            DispatchQueue.main.async { completion(steps) }
        }
        
        self.healthStore.execute(query)
    }
    
    // MARK: - Water Intake (ml)
    
    func fetchWaterIntake(completion: @escaping (Double) -> Void) {
        guard
            self.isHealthKitAvailable(),
            let type = HKQuantityType.quantityType(forIdentifier: .dietaryWater)
        else {
            completion(0)
            return
        }
        
        let query = HKStatisticsQuery(
            quantityType: type,
            quantitySamplePredicate: self.todayPredicate(),
            options: .cumulativeSum
        ) { _, result, _ in
            let water = result?.sumQuantity()?.doubleValue(
                for: HKUnit.literUnit(with: .milli)
            ) ?? 0
            DispatchQueue.main.async { completion(water) }
        }
        
        self.healthStore.execute(query)
    }
    
    // MARK: - Calories Consumed (kcal)
    
    func fetchCaloriesConsumed(completion: @escaping (Double) -> Void) {
        guard
            self.isHealthKitAvailable(),
            let type = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed)
        else {
            completion(0)
            return
        }
        
        let query = HKStatisticsQuery(
            quantityType: type,
            quantitySamplePredicate: self.todayPredicate(),
            options: .cumulativeSum
        ) { _, result, error in
            let calories = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
            DispatchQueue.main.async { completion(calories) }
        }
        
        self.healthStore.execute(query)
    }
    
    // MARK: - Latest Weight (kg)
    
    func fetchLatestWeight(completion: @escaping (Double) -> Void) {
        guard
            self.isHealthKitAvailable(),
            let type = HKQuantityType.quantityType(forIdentifier: .bodyMass)
        else {
            completion(0)
            return
        }
        
        let query = HKSampleQuery(
            sampleType: type,
            predicate: nil,
            limit: 1,
            sortDescriptors: [
                NSSortDescriptor(
                    key: HKSampleSortIdentifierStartDate,
                    ascending: false
                )
            ]
        ) { _, results, _ in
            let weight = (results?.first as? HKQuantitySample)?
                .quantity.doubleValue(for: .gramUnit(with: .kilo)) ?? 0
            DispatchQueue.main.async { completion(weight) }
        }
        
        self.healthStore.execute(query)
    }
    
    // MARK: - Latest Heart Rate (BPM)
    
    func fetchLatestHeartRate(completion: @escaping (Double) -> Void) {
        guard
            self.isHealthKitAvailable(),
            let type = HKQuantityType.quantityType(forIdentifier: .heartRate)
        else {
            completion(0)
            return
        }
        
        let query = HKSampleQuery(
            sampleType: type,
            predicate: self.last24HoursPredicate(),
            limit: 1,
            sortDescriptors: [
                NSSortDescriptor(
                    key: HKSampleSortIdentifierStartDate,
                    ascending: false
                )
            ]
        ) { _, results, _ in
            let bpm = (results?.first as? HKQuantitySample)?
                .quantity.doubleValue(
                    for: HKUnit.count().unitDivided(by: .minute())
                ) ?? 0
            DispatchQueue.main.async { completion(bpm) }
        }
        
        self.healthStore.execute(query)
    }
    
    // MARK: - Sleep Duration (hours)
    
    func fetchTotalSleepHours(completion: @escaping (Double) -> Void) {
        guard
            isHealthKitAvailable(),
            let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)
        else {
            completion(0)
            return
        }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)
        
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfToday,
            end: now,
            options: []
        )
        
        let query = HKSampleQuery(
            sampleType: sleepType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, results, error in
            let totalSleep = results?
                .compactMap { $0 as? HKCategorySample }
                .reduce(0.0) { total, sample in
                    total + sample.endDate.timeIntervalSince(sample.startDate) / 3600
                } ?? 0
            
            DispatchQueue.main.async {
                completion(totalSleep)
            }
        }
        
        healthStore.execute(query)
    }
    
    func isStepCountAuthorized() -> Bool {
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount)
        else { return false }
        print(self.healthStore.authorizationStatus(for: type))
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    func isDietaryWaterAuthorized() -> Bool {
        guard
            let type = HKQuantityType.quantityType(forIdentifier: .dietaryWater)
        else { return false }
        
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    func isDietaryEnergyConsumedAuthorized() -> Bool {
        guard
            let type = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed)
        else { return false }
        
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    
    func isBodyMassAuthorized() -> Bool {
        guard
            let type = HKQuantityType.quantityType(forIdentifier: .bodyMass)
        else { return false }
        
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    func isHeartRateAuthorized() -> Bool {
        guard
            let type = HKQuantityType.quantityType(forIdentifier: .heartRate)
        else { return false }
        
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    func isSleepAnalysisAuthorized() -> Bool {
        guard
            let type = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)
        else { return false }
        
        return self.healthStore.authorizationStatus(for: type) == .sharingAuthorized
    }
    
    func limit(for type: GoalType) -> GoalLimit {
        switch type {
        case .step:
            return GoalLimit(min: 1000, max: 50000)
        case .water:
            return GoalLimit(min: 500, max: 5000)          // mL
        case .calories:
            return GoalLimit(min: 1000, max: 6000)
        case .weight:
            return GoalLimit(min: 30, max: 200)        // kg
        case .sleep:
            return GoalLimit(min: 1, max: 24)          // hours
        }
    }
}

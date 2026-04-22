//
//  FitnessTrackerModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 08/04/25.
//

import Foundation
struct FitnessTrackerModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [FitnessTrackerData]?
}

// MARK: - Datum
struct FitnessTrackerData: Codable {
    var id: Int?
    var title, description: String?
    var filePath: String?
    var type, measureUnit: Int?
    var unitName: String?
    var goal: Goal?
    var currentValue: CurrentValue?

    enum CodingKeys: String, CodingKey {
        case id, title, description
        case filePath = "file_path"
        case type
        case measureUnit = "measure_unit"
        case unitName = "unit_name"
        case goal
        case currentValue = "current_value"
    }
}
struct CurrentValue: Codable {
    var id, userID, type: Int?
    var value: String?
    var metadata: Metadata?
    var date, recordedAt, timestamp, formatedMessage: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case type, value, metadata, date
        case recordedAt = "recorded_at"
        case timestamp
        case formatedMessage = "formated_message"
    }
}

// MARK: - Goal
struct Goal: Codable {
    var id, userID, typeID, type: Int?
    var goalRepeatType: Int?
    var targetValue: String?
    var metadata: Metadata?
    var goalDate, timestamp: String?
    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case typeID = "type_id"
        case type
        case goalRepeatType = "goal_repeat_type"
        case targetValue = "target_value"
        case metadata
        case goalDate = "goal_date"
        case timestamp
    }
}
struct Metadata: Codable {
    var bpmMin, bpmMax: String?
    enum CodingKeys: String, CodingKey {
        case bpmMin = "bpm_min"
        case bpmMax = "bpm_max"
    }
}

struct ResponseModel: Codable {
    var code : Int?
    var data : String?
    var message : String?
    var status : Bool?
}

//
//  AddReminderModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 02/04/25.
//

import Foundation
struct AddReminderModel: Codable {
    var code, status: Int?
    var message: String?
    var data: AddReminderData?
}

// MARK: - DataClass
struct AddReminderData: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var  announcesFromName: String?
    var repeatType: Int?
    var startDate, startTime, startAt, startEpochTime: String?
    var reminderFor,announcesFrom, isFollowUp: Int?
    var notes: String?
    var userID, status: Int?
    var parentReminderID, timestamp: String?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description
        case announcesFrom = "announces_from"
        case announcesFromName = "announces_from_name"
        case repeatType = "repeat_type"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case reminderFor = "reminder_for"
        case isFollowUp = "is_follow_up"
        case notes
        case userID = "user_id"
        case status
        case parentReminderID = "parent_reminder_id"
        case timestamp
    }
}

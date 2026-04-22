//
//  TaskForModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 01/04/25.
//

import Foundation

// MARK: - Welcome
struct TaskForModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [TaskForData]?
}

// MARK: - Datum
struct TaskForData: Codable {
    var id: Int?
    var firstName, lastName: String?
    var relation, isDefault, isSomeoneElse, isFamily: Int?
    var voiceID, voiceAudioURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case relation
        case isDefault = "is_default"
        case isSomeoneElse = "is_someone_else"
        case isFamily = "is_family"
        case voiceID = "voice_id"
        case voiceAudioURL = "voice_audio_url"
    }
}

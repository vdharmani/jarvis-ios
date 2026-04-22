//
//  AddNameModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 20/02/25.
//

import Foundation
struct AddNameModel: Codable {
    var code, status: Int?
    var message: String?
    var data: AddNameData?
}

// MARK: - DataClass
struct AddNameData: Codable {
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

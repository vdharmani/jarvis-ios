//
//  SignUpModel.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
struct SignUpModel: Codable {
    var code, status: Int?
    var message: String?
    var data: SignUpData?
}

// MARK: - DataClass
struct SignUpData: Codable {
    var id: Int?
    var firstName, lastName: String?
    var profileImage: String?
    var email: String?
    var role: Int?
    var timestamp, phoneNo, countryCode: String?
    var isNewUser, onboardingStep, signupType: Int?
    var voiceID, voiceAudioURL: String?
    var notifyAnnoucements, notifyCommunication, notifyReminders: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case profileImage = "profile_image"
        case email, role, timestamp
        case phoneNo = "phone_no"
        case countryCode = "country_code"
        case isNewUser = "is_new_user"
        case onboardingStep = "onboarding_step"
        case signupType = "signup_type"
        case voiceID = "voice_id"
        case voiceAudioURL = "voice_audio_url"
        case notifyAnnoucements = "notify_annoucements"
        case notifyCommunication = "notify_communication"
        case notifyReminders = "notify_reminders"
    }
}

//
//  ProfileModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 24/02/25.
//

import Foundation
struct ProfileModel: Codable {
    var code, status: Int?
    var message: String?
    var data: LoginData?
}

// MARK: - DataClass
struct ProfileData: Codable {
    var id,notify_microphone,notify_location,notify_notification: Int?
    var firstName, lastName, profileImage, email: String?
    var role: Int?
    var timestamp, phoneNo, countryCode: String?
    var isNewUser, onboardingStep, signupType: Int?
    var voiceID, voiceAudioURL: String?
    var notifyAnnoucements, notifyCommunication, notifyReminders: Int?
    var appleID, googleID: String?

    enum CodingKeys: String, CodingKey {
        case id,notify_microphone,notify_location,notify_notification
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
        case appleID = "apple_id"
        case googleID = "google_id"
    }
}

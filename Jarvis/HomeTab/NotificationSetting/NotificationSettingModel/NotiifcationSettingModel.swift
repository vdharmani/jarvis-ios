//
//  NotiifcationSettingModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 17/11/25.
//

import Foundation
struct NotiifcationSettingModel: Codable {
    var code, status: Int?
    var message: String?
    var data: NotiifcationSettingData?
}

// MARK: - DataClass
struct NotiifcationSettingData: Codable {
    var id: Int?
    var firstName, lastName, profileImage, email: String?
    var role: Int?
    var timestamp, phoneNo, countryCode: String?
    var isNewUser, onboardingStep, signupType: Int?
    var voiceID, voiceAudioURL: String?
    var notifyAnnoucements, notifyCommunication, notifyReminders, notifyNotification: Int?
    var notifyMicrophone, notifyLocation: Int?
    var appleID, googleID: String?
    var itunesConnected: Int?
    var itunesToken: String?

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
        case notifyNotification = "notify_notification"
        case notifyMicrophone = "notify_microphone"
        case notifyLocation = "notify_location"
        case appleID = "apple_id"
        case googleID = "google_id"
        case itunesConnected = "itunes_connected"
        case itunesToken = "itunes_token"
    }
}

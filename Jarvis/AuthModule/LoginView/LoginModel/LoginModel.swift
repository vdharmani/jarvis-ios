//
//  LoginModel.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
import Alamofire
import SVProgressHUD

struct LoginModel: Codable {
    var code, status: Int?
    var message: String?
    var data: LoginData?
    var authToken: String?
    var onboardingData: OnboardingData?
    
    enum CodingKeys: String, CodingKey {
        case code, status, message, data
        case authToken = "auth_token"
        case onboardingData = "onboarding_data"
    }
}

// MARK: - DataClass
struct LoginData: Codable {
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

// MARK: - OnboardingData
struct OnboardingData: Codable {
    var videos: [Video]?
    
    var userProfileNames: [MembersProfile]?
    var notificationPreferences: NotificationPreferences?
    var notificationStatusOverall: Int?
    var voiceDetail: VoiceDetail?
    var membersProfile: [MembersProfile]?
    
    enum CodingKeys: String, CodingKey {
        case videos
        case userProfileNames = "user_profile_names"
        case notificationPreferences = "notification_preferences"
        case notificationStatusOverall = "notification_status_overall"
        case voiceDetail = "voice_detail"
        case membersProfile = "members_profile"
    }
}
struct MembersProfile: Codable {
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
// MARK: - NotificationPreferences
struct NotificationPreferences: Codable {
    var notifyAnnoucements, notifyCommunication, notifyReminders: Int?
    
    enum CodingKeys: String, CodingKey {
        case notifyAnnoucements = "notify_annoucements"
        case notifyCommunication = "notify_communication"
        case notifyReminders = "notify_reminders"
    }
}

// MARK: - Video
struct Video: Codable {
    var title, description: String?
    var videoURL: String?
    var thumbnailURL: String?
    
    enum CodingKeys: String, CodingKey {
        case title, description
        case videoURL = "video_url"
        case thumbnailURL = "thumbnail_url"
    }
}

// MARK: - VoiceDetail
struct VoiceDetail: Codable {
    var voiceID, voiceAudioURL: String?
    
    enum CodingKeys: String, CodingKey {
        case voiceID = "voice_id"
        case voiceAudioURL = "voice_audio_url"
    }
}

//Mark Apple Model

// MARK: - Welcome
struct AppleLoginModel: Codable {
    var code, status: Int?
    var message: String?
    var data: AppleLoginData?
    var authToken: String?
    var onboardingData: OnboardingData?
    
    enum CodingKeys: String, CodingKey {
        case code, status, message, data
        case authToken = "auth_token"
        case onboardingData = "onboarding_data"
    }
}

// MARK: - DataClass
struct AppleLoginData: Codable {
    var id: Int?
    var firstName, lastName: String?
    var profileImage: String?
    var email: String?
    var role: Int?
    var timestamp, phoneNo, countryCode: String?
    var isNewUser, onboardingStep, signupType: Int?
    var voiceID, voiceAudioURL: String?
    var notifyAnnoucements, notifyCommunication, notifyReminders: Int?
    var appleID: String?
    var googleID: String?
    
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
        case appleID = "apple_id"
        case googleID = "google_id"
    }
}

// MARK: - OnboardingData
struct OnboardingDataApple: Codable {
    var videos: [Video]?
    var userProfileNames: [MembersProfile]?
    var notificationPreferences: NotificationPreferences?
    var notificationStatusOverall: Int?
    var voiceDetail: VoiceDetail?
    var membersProfile: [MembersProfile]?
    
    enum CodingKeys: String, CodingKey {
        case videos
        case userProfileNames = "user_profile_names"
        case notificationPreferences = "notification_preferences"
        case notificationStatusOverall = "notification_status_overall"
        case voiceDetail = "voice_detail"
        case membersProfile = "members_profile"
    }
}

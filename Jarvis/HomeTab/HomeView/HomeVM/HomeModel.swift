//
//  HomeModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 02/04/25.
//

import Foundation
// MARK: - Welcome
struct HomeModel: Codable {
    var code, status: Int?
    var message: String?
    var data: HomeData?
}

// MARK: - DataClass
struct HomeData: Codable {
    var music: [MusicModel]?
    var devices: [Reminder]?
    var tasks: [AddTaskData]?
    var reminders: [Reminder]?
    var fitnessTracker: [FitnessTrackerData]?
    var events: [Events]?
    var notificationCount: Int?
    var user: UserData?
    
    enum CodingKeys: String, CodingKey {
        case music, devices, tasks, reminders, events
        case fitnessTracker = "fitness_tracker"
        case notificationCount = "notification_count"
    }
}

struct FitnessTrackData: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var file_path: String?
    var type : Int?
    var measure_unit: Int?
    var unit_name: String?
    var goal: Goal?
    var current_value: CurrentValue?
}

struct FitnessCurrentData: Codable {
    var id: Int?
    var user_id: Int?
    var type: Int?
    var value: String?
    var metadata: FitnessCurrentMetaData?
    var date: String?
    var recorded_at: String?
    var timestamp: String?
    var formated_message: String?
}

struct FitnessCurrentMetaData: Codable {
    var bpm_max: String?
    var bpm_min: String?
}

struct FitnessGoal: Codable {
    var id: Int?
    var user_id: Int?
    var type_id: Int?
    var type: Int?
    var goal_repeat_type: Int?
    var target_value: String?
    var metadata: FitnessMetadata?
    var goal_date: String?
    var timestamp: String?
}

struct FitnessMetadata: Codable {
    var bpm_min: String?
    var bpm_max: String?
}

struct UserData: Codable {
    var id: Int?
    var email: String?
    var role: Int?
    var timestamp: String?
    var firstname: String?
    var lastname: String?
    var profileImage: String?
    var phoneNo: String?
    var countryCode: String?
    var isNewUser: Int?
    var onboardingStep: Int?
    var signupType: Int?
    var voiceId: String?
    var voiceAudioUrl: String?
    var notifyAnnoucements: Int?
    var notifyCommunication: Int?
    var notifyReminders: Int?
    var appleId: String?
    var googleId: String?
    var itunesConnected: Int?
    var itunesToken: String?
    
    enum CodingKeys: String, CodingKey {
        case id, email, role, timestamp
        case firstname = "first_name"
        case lastname = "last_name"
        case profileImage = "profile_image"
        case phoneNo = "phone_no"
        case countryCode = "country_code"
        case isNewUser = "is_new_user"
        case onboardingStep = "onboarding_step"
        case signupType = "signup_type"
        case voiceId = "voice_id"
        case voiceAudioUrl = "voice_audio_url"
        case notifyAnnoucements = "notify_annoucements"
        case notifyCommunication = "notify_communication"
        case notifyReminders = "notify_reminders"
        case appleId = "apple_id"
        case googleId = "google_id"
        case itunesConnected = "itunes_connected"
        case itunesToken = "itunes_token"
    }
}



struct MusicResponseModel: Codable {
    var status: Int?
    var message: String?
    var data: [MusicModel]?
    var code: Int?
}


struct MusicModel: Codable {
    let artist_id: String?
    let artist_name: String?
    let artist_view_url: String?
    
    let artwork_url_100: String?
    let artwork_url_60: String?
    let artwork_url_30: String?
    
    let collection_artist_id: String?
    let collection_artist_name: String?
    let collection_censored_name: String?
    let collection_explicitness: String?
    let collection_id: String?
    let collection_name: String?
    let collection_price: String?
    let collection_view_url: String?
    
    let country: String?
    let currency: String?
    
    let disc_count: Int?
    let disc_number: Int?
    let is_streamable: Bool?
    
    let kind: String?
    let preview_url: String?
    let primary_genre_name: String?
    let release_date: String?
    
    let timestamp: String?
    let track_censored_name: String?
    let track_count: Int?
    let track_explicitness: String?
    let track_id: String?
    let track_name: String?
    let track_number: Int?
    let track_price: String?
    let track_time_millis: Int?
    let track_view_url: String?
    
    let user_id: String?
    let wrapper_type: String?
    
    // ✅ Initializer
    init(
        track_id: String?,
        track_name: String?,
        track_price: String?,
        track_view_url: String?,
        track_censored_name: String?,
        track_time_millis: Int?,
        track_number: Int?,
        track_count: Int?,
        artwork_url_100: String?
    ) {
        self.artist_id = nil
        self.artist_name = nil
        self.artist_view_url = nil
        
        self.artwork_url_100 = artwork_url_100
        self.artwork_url_60 = nil
        self.artwork_url_30 = nil
        
        self.collection_artist_id = nil
        self.collection_artist_name = nil
        self.collection_censored_name = nil
        self.collection_explicitness = nil
        self.collection_id = nil
        self.collection_name = nil
        self.collection_price = nil
        self.collection_view_url = nil
        
        self.country = nil
        self.currency = nil
        
        self.disc_count = nil
        self.disc_number = nil
        self.is_streamable = nil
        
        self.kind = nil
        self.preview_url = nil
        self.primary_genre_name = nil
        self.release_date = nil
        
        self.timestamp = nil
        self.track_censored_name = track_censored_name
        self.track_count = track_count
        self.track_explicitness = nil
        self.track_id = track_id
        self.track_name = track_name
        self.track_number = track_number
        self.track_price = track_price
        self.track_time_millis = track_time_millis
        self.track_view_url = track_view_url
        
        self.user_id = nil
        self.wrapper_type = nil
    }
    
    // ✅ Place this OUTSIDE the init, but inside the struct
    func convertDict() -> NSMutableDictionary {
        let dict = NSMutableDictionary()
        dict.setValue(self.track_id, forKey: "track_id")
        dict.setValue(self.track_name, forKey: "track_name")
        dict.setValue(self.track_price, forKey: "track_price")
        dict.setValue(self.track_view_url, forKey: "track_view_url")
        dict.setValue(self.track_censored_name, forKey: "track_censored_name")
        dict.setValue(self.track_time_millis, forKey: "track_time_millis")
        dict.setValue(self.track_number, forKey: "track_number")
        dict.setValue(self.track_count, forKey: "track_count")
        dict.setValue(self.artwork_url_100, forKey: "artwork_url_100")
        dict.setValue(self.artist_name, forKey: "artist_name")
        dict.setValue(self.collection_name, forKey: "collection_name")
        dict.setValue(self.preview_url, forKey: "preview_url")
        dict.setValue(self.wrapper_type, forKey: "wrapper_type")
        return dict
    }
}




// MARK: - Reminder
struct Reminder: Codable {
    var id: Int?
    var title: String?
    var description: String?
    var announcesFrom: Int?
    var announcesFromName: String?
    var repeatType: Int?
    var startDate: String?
    var startTime: String?
    var startAt: String?
    var startEpochTime: String?
    var reminderFor: Int?
    var isFollowUp: Int?
    var notes: String?
    var userId: Int?
    var status: Int?
    var parentReminderId: String?
    var timestamp: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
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
        case userId = "user_id"
        case status
        case parentReminderId = "parent_reminder_id"
        case timestamp
    }
    
}

struct Events : Codable {
    let id : Int?
    let title : String?
    let description : String?
    let all_day_event : Int?
    let start_date : String?
    let start_time : String?
    let start_at : String?
    let start_epoch_time : String?
    let end_date : String?
    let end_time : String?
    let end_at : String?
    let end_epoch_time : String?
    let calender_type : Int?
    let loc_name : String?
    let loc_lat : String?
    let loc_lng : String?
    let loc_city : String?
    let loc_state : String?
    let loc_district : String?
    let loc_zipcode : String?
    let loc_country : String?
    let notes : String?
    let user_id : Int?
    let distance : String?
    var address:String?
}

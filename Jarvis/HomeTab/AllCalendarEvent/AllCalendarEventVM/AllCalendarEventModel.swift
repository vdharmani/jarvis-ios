//
//  AllCalendarEventModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 16/04/25.
//

import Foundation

// MARK: - Welcome
struct AllCalendarEventModel: Codable {
    var code, status: Int?
    var message: String?
    var data: AllCalendarEventData?
}

// MARK: - DataClass
struct AllCalendarEventData: Codable {
    var id: Int?
    var title, description: String?
    var allDayEvent: Int?
    var startDate, startTime, startAt, startEpochTime: String?
    var endDate, endTime, endAt, endEpochTime: String?
    var calenderType: Int?
    var locName, locLat, locLng, locCity: String?
    var locState, locDistrict, locZipcode, locCountry: String?
    var notes: String?
    var userID: Int?
    var distance: String?

    enum CodingKeys: String, CodingKey {
        case id, title, description
        case allDayEvent = "all_day_event"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case endDate = "end_date"
        case endTime = "end_time"
        case endAt = "end_at"
        case endEpochTime = "end_epoch_time"
        case calenderType = "calender_type"
        case locName = "loc_name"
        case locLat = "loc_lat"
        case locLng = "loc_lng"
        case locCity = "loc_city"
        case locState = "loc_state"
        case locDistrict = "loc_district"
        case locZipcode = "loc_zipcode"
        case locCountry = "loc_country"
        case notes
        case userID = "user_id"
        case distance
    }
}



struct GetAllCalendarModel: Codable {
    var code, status: Int?
    var message: String?
    var data: [GetAllCalendarData]?
    var total_count:Int?
    var per_page:Int?
    var total_page:Int?
}

// MARK: - Datum
struct GetAllCalendarData: Codable {
    var id: Int?
    var title, description: String?
    var allDayEvent: Int?
    var startDate, startTime, startAt, startEpochTime: String?
    var endDate, endTime, endAt, endEpochTime: String?
    var calenderType: Int?
    var locName, locLat, locLng, locCity: String?
    var locState, locDistrict, locZipcode, locCountry,address: String?
    var notes: String?
    var userID: Int?
    var distance: String?

    enum CodingKeys: String, CodingKey {
        case id, title, description
        case allDayEvent = "all_day_event"
        case startDate = "start_date"
        case startTime = "start_time"
        case startAt = "start_at"
        case startEpochTime = "start_epoch_time"
        case endDate = "end_date"
        case endTime = "end_time"
        case endAt = "end_at"
        case endEpochTime = "end_epoch_time"
        case calenderType = "calender_type"
        case locName = "loc_name"
        case locLat = "loc_lat"
        case locLng = "loc_lng"
        case locCity = "loc_city"
        case locState = "loc_state"
        case locDistrict = "loc_district"
        case locZipcode = "loc_zipcode"
        case locCountry = "loc_country"
        case notes
        case userID = "user_id"
        case distance
        case address
    }
}

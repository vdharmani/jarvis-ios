//
//  AIResponse.swift
//  Jarvis
//
//  Created by dharmani on 02-03-2026.
//
import Foundation

// MARK: - AIResponse
struct AIResponse: Codable {
    let success: Bool
    let latencyMs: Int
    let data: AIResponseData

    enum CodingKeys: String, CodingKey {
        case success
        case latencyMs = "latency_ms"
        case data
    }
}

// MARK: - AIResponseData
struct AIResponseData: Codable {
 
    let description:String?
    let repeat_type:String?
    let start_epoch_time:String?
    let title:String?
    let start_time:String?
    let start_date:String?
    let address:String?
    let all_day_event:Int?
    var end_date:String?
    var end_epoch_time:String?
    var end_time:String?
    let location:String?
    let song_title:String?
    let artist_name:String?
    let playlist_or_album:String?
    let light_name:String?
    let light_state:String?
    let color_hex:String?

}

// MARK: - AIEntities
struct AIEntities: Codable {
    let title: String?
    let time: String?

    enum CodingKeys: String, CodingKey {
        case title = "title"
        case time = "time"
    }
}

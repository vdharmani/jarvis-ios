//
//  SpotifySearchResponse.swift
//  Jarvis
//
//  Created by dharmani on 31/12/25.
//

struct SpotifySearchResponse: Codable {
    let tracks: TracksResponse?
}

struct TracksResponse: Codable {
    let href: String?
    let limit: Int?
    let next: String?
    let offset: Int?
    let previous: String?
    let total: Int?
    let items: [Track]?
}

struct Track: Codable {
    let id: String?
    let name: String?
    let uri: String?
    let artists: [Artist]?
    let album: Album?
}

struct Album: Codable {
    let id: String?
    let name: String?
    let releaseDate: String?
    let totalTracks: Int?
    let images: [AlbumImage]?

    enum CodingKeys: String, CodingKey {
        case id, name, images
        case releaseDate = "release_date"
        case totalTracks = "total_tracks"
    }
}

struct Artist: Codable {
    let id: String?
    let name: String?
}

struct AlbumImage: Codable {
    let height: Int?
    let width: Int?
    let url: String?
}

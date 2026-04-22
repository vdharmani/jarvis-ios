//
//  YoutubeMusicAudio.swift
//  Jarvis
//
//  Created by Dharmani Apps on 21/02/25.
//

import Foundation

class YoutubeMusicAudio{
    
//    static let shared = YoutubeMusicAudio()
//    AIzaSyAKxyGsV-MphbhtYugAumRK1s7SOPNv6bc      AIzaSyAlT7fnXgdrIwjnrlmtZoHxGpiOt558pak
    let apiKey = "AIzaSyAlT7fnXgdrIwjnrlmtZoHxGpiOt558pak"
    func searchYouTube(query: String, completion: @escaping ([VideoItem]?) -> Void) {
        let apiKey = apiKey
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://www.googleapis.com/youtube/v3/search?part=snippet&q=\(queryEncoded)&type=video&key=\(apiKey)"
        
        guard let url = URL(string: urlString) else { return }

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching data:", error?.localizedDescription ?? "Unknown error")
                completion(nil)
                return
            }
            do {
                let decodedResponse = try JSONDecoder().decode(YouTubeSearchResponse.self, from: data)
                completion(decodedResponse.items)
            } catch {
                print("Error decoding JSON:", error.localizedDescription)
                completion(nil)
            }
        }
        task.resume()
    }
}
import Foundation

struct YouTubeSearchResponse: Codable {
    let items: [VideoItem]
}

struct VideoItem: Codable {
    let id: VideoID
    let snippet: Snippet
}

struct VideoID: Codable {
    let videoId: String?
}

struct Snippet: Codable {
    let title: String
    let description: String
    let thumbnails: Thumbnail
}

struct Thumbnail: Codable {
    let medium: ThumbnailDetails
}

struct ThumbnailDetails: Codable {
    let url: String
}

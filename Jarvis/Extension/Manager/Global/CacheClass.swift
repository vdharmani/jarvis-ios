//
//  CacheClass.swift
//  Jarvis
//
//  Created by Dharmani Apps on 10/04/25.
//

//import Foundation
//import Alamofire
//public enum Result<T> {
//    case success(T)
//    case failure(NSError)
//}
//
//enum FileType {
//    case video
//    case audio
//}
//class CacheManager {
//    
//    static let shared = CacheManager()
//    
//    private let fileManager = FileManager.default
//    
//    private lazy var mainDirectoryUrl: URL = {
//        
//        let documentsUrl = self.fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
//        return documentsUrl
//    }()
//    
//    let sessionManager: Session = {
//        //2
//        let configuration = URLSessionConfiguration.af.default
//        //3
//        configuration.timeoutIntervalForRequest = 30
//        configuration.waitsForConnectivity = true
//        //4
//        return Session(configuration: configuration)
//    }()
//    
//    func getFileWith(stringUrl: String,fileType:FileType,completionHandler: @escaping (Result<URL>) -> Void) {
//        if stringUrl.contains(".m3u8"){
//            if let url = URL(string: stringUrl){
//                ASVideoPlayerController.sharedVideoPlayer.setupVideoFor(url: stringUrl, volume: "1")
//                completionHandler(Result.success(url))
//            }
//        }
//        else{
//            if let url = URL(string: stringUrl){
//                
//                
//                let file = self.directoryFor(stringUrl: stringUrl)
//                
//                guard !self.fileManager.fileExists(atPath: fileType == .audio ? file.path + ".mp3" : file.path)  else {
//                    completionHandler(Result.success(file))
//                    return
//                }
//                
//                DispatchQueue.global().async {
//                    
//                    self.download(url: url)
//                    
//                    completionHandler(Result.success(url))
//                }
//            }
//        }
//    }
//    
//    private func directoryFor(stringUrl: String) -> URL {
//        
//        let fileURL = URL(string: stringUrl)!.lastPathComponent
//        
//        let file = self.mainDirectoryUrl.appendingPathComponent(fileURL)
//        
//        return file
//    }
//    
//    func download(url:URL){
//        let destination = DownloadRequest.suggestedDownloadDestination(for: .documentDirectory)
//        
//        self.sessionManager.download(
//            url,
//            method: .get,
//            parameters: nil,
//            headers: nil,
//            to: destination).response(completionHandler: { (DefaultDownloadResponse) in
//                if let URl = DefaultDownloadResponse.fileURL{
//                    
//                    if let data = self.loadFileFromLocalPath(URl){
//                        let file = self.directoryFor(stringUrl: URl.absoluteString)
//                        try? data.write(to: file, options: [.atomic, .completeFileProtection])
//                    }
//                }
//            }
//        )
//    }
//    
//    
//    func loadFileFromLocalPath(_ localFilePath: URL) ->Data? {
//        return try? Data(contentsOf: localFilePath)
//    }
//}

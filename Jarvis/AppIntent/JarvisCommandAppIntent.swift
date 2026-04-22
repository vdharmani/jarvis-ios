//
//  JarvisCommandAppIntent.swift
//  Jarvis
//
//  Created by dharmani on 02-03-2026.
//

import AppIntents
import Foundation
import CoreMedia
import UIKit

// A simple error structure to handle failures
struct APIError: Error, LocalizedError {
    let errorDescription: String?
}


extension Notification.Name {
    static let siriCommandDidSucceed = Notification.Name("siriCommandDidSucceed")
}

@MainActor
func isAppReallyActive() -> Bool {
    for scene in UIApplication.shared.connectedScenes {
        if let windowScene = scene as? UIWindowScene,
           windowScene.activationState == .foregroundActive {
            return true
        }
    }
    return false
}

// A thread-safe wrapper to prevent continuation leaks and deadlocks in background tasks
private final class ContinuationManager: @unchecked Sendable {
    private var continuation: CheckedContinuation<APIResponse<AIResponseData>, Error>?
    private var isCompleted = false // Add a flag to track state to prevent race conditions
    private let lock = NSLock()
    
    func set(_ continuation: CheckedContinuation<APIResponse<AIResponseData>, Error>) {
        lock.lock()
        defer { lock.unlock() }
        
        // If the task was cancelled BEFORE set() was called, resume immediately!
        if isCompleted {
            continuation.resume(throwing: CancellationError())
        } else {
            self.continuation = continuation
        }
    }
    
    func resume(returning value: APIResponse<AIResponseData>) {
        lock.lock()
        defer { lock.unlock() }
        
        guard !isCompleted else { return } // Prevent double-resume
        isCompleted = true
        continuation?.resume(returning: value)
        continuation = nil
    }
    
    func resume(throwing error: Error) {
        lock.lock()
        defer { lock.unlock() }
        
        guard !isCompleted else { return } // Prevent double-resume
        isCompleted = true
        continuation?.resume(throwing: error)
        continuation = nil
    }
}


struct PlayMusicIntent: AppIntent {
    static var title: LocalizedStringResource = "Play Music"
    @Parameter(
        title: "What do you want to play?",
        requestValueDialog: "What music should I play?"
    )
    var query: String
    static var openAppWhenRun: Bool = true
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let cleanedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let baseURL = URL(string: "myapp://") else {
            return .result(
                opensIntent: OpenURLIntent(URL(string: "https://google.com")!),
                dialog: IntentDialog("App configuration error.")
            )
        }
        
        let baseIntent = OpenURLIntent(baseURL)
        if cleanedQuery.isEmpty {
            return .result(
                opensIntent: baseIntent,
                dialog: IntentDialog("Please tell me what you want to play.")
            )
        }
        
        let encodedQuery = cleanedQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let spotifyURL = URL(string: "spotify:search:\(encodedQuery)") else {
            return .result(
                opensIntent: baseIntent,
                dialog: IntentDialog("Couldn't process your request.")
            )
        }
        let spotifyIntent = OpenURLIntent(spotifyURL)
        var shouldOpenSpotify = true
        await MainActor.run {
            if UIApplication.shared.applicationState == .active {
                shouldOpenSpotify = false
                SpotifyManager.shared.assignAppRemote()
                Task {
                    await SpotifyManager.shared.connect()
                    await SpotifyManager.shared.playFromAI(songName: "", artistName: "")
                }
            }
        }
        return .result(
            opensIntent: shouldOpenSpotify ? spotifyIntent : baseIntent,
            dialog: IntentDialog("Playing \(cleanedQuery)")
        )
    }
}


struct CreateEventIntent: AppIntent {
    static var title: LocalizedStringResource = "Jarvis Assistant"
    
    @Parameter(title: "Command", requestValueDialog: "How can I help you?")
    var command: String
    
    @Parameter(title: "Second Question")
    var secondQuestion: String?
    
    @Parameter(title: "Third Question")
    var thirdQuestion: String?
    
    @Parameter(title: "Fourth Question")
    var fourthQuestion: String?
    
    @Parameter(title: "Fifth Question")
    var fifthQuestion: String?
    
    static var openAppWhenRun: Bool = true
    
    static var oneTime = false
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        var conversationHistory: [[String: String]] = []
        do {
            // Initial AI call
            var aiResponse = try await fetchAIResponse(text: command, history: conversationHistory)
            
            conversationHistory.append(["role": "user", "content": command])
            conversationHistory.append(["role": "assistant", "content": aiResponse.reply_text ?? ""])


            // Turn 2
            if aiResponse.needs_more_info == true {
                let dialog = IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
                let userAnswer = try await self.$secondQuestion.requestValue(dialog)
                
                aiResponse = try await fetchAIResponse(text: userAnswer, history: conversationHistory)
                conversationHistory.append(["role": "user", "content": userAnswer])
                conversationHistory.append(["role": "assistant", "content": aiResponse.reply_text ?? ""])
            }

            // Turn 3
            if aiResponse.needs_more_info == true {
                let dialog = IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
                let userAnswer = try await self.$thirdQuestion.requestValue(dialog)
                
                aiResponse = try await fetchAIResponse(text: userAnswer, history: conversationHistory)
                conversationHistory.append(["role": "user", "content": userAnswer])
                conversationHistory.append(["role": "assistant", "content": aiResponse.reply_text ?? ""])
            }

            // Turn 4
            if aiResponse.needs_more_info == true {
                let dialog = IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
                let userAnswer = try await self.$fourthQuestion.requestValue(dialog)
                
                aiResponse = try await fetchAIResponse(text: userAnswer, history: conversationHistory)
                conversationHistory.append(["role": "user", "content": userAnswer])
                conversationHistory.append(["role": "assistant", "content": aiResponse.reply_text ?? ""])
            }

            // Turn 5
            if aiResponse.needs_more_info == true {
                let dialog = IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
                let userAnswer = try await self.$fifthQuestion.requestValue(dialog)
                
                aiResponse = try await fetchAIResponse(text: userAnswer, history: conversationHistory)
                conversationHistory.append(["role": "user", "content": userAnswer])
                conversationHistory.append(["role": "assistant", "content": aiResponse.reply_text ?? ""])
            }

            if aiResponse.needs_more_info == true {
                return .result(
                    dialog: IntentDialog("\(aiResponse.reply_text ?? "") Please start a new request.")
                )
            } else {
                return .result(
                    dialog: IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
                )
            }

        } catch {
            return .result(dialog: "Sorry, I couldn't connect to Jarvis right now.")
        }
    }
    
    func askNext(_ aiResponse: APIResponse<AIResponseData>,_ history: inout [[String: String]],_ param: Parameter<String?>) async throws -> APIResponse<AIResponseData> {
        let dialog = IntentDialog(stringLiteral: aiResponse.reply_text ?? "")
        let answer = try await param.requestValue(dialog)
        let response = try await fetchAIResponse(text: answer, history: history)
        history.append(["role": "user", "content": answer])
        history.append(["role": "assistant", "content": response.reply_text ?? ""])
        return response
    }
    
    // MARK: - CORE API LOGIC (FULL FROM YOUR CODE)
    func fetchAIResponse(text: String, history: [[String: String]]) async throws -> APIResponse<AIResponseData> {
        return try await withThrowingTaskGroup(of: APIResponse<AIResponseData>.self) { group in
            group.addTask {
                let manager = ContinuationManager()
                return try await withTaskCancellationHandler {
                    return try await withCheckedThrowingContinuation { continuation in
                        manager.set(continuation)
                        let params: [String: Any] = [
                            "user_text": text,
                            "history": history,
                            "user_timezone": TimeZone.current.identifier
                        ]
                        
                        VoiceCommandService.jarvisCommand(params: params).request(t: AIResponseData.self, showloader: false, token: "142a500388ed1285375183d49ac4ccf4c57691c4c22fee21120209c2568e43be") { result in
                                switch result {
                                case .success(let apiResponse):
                                    // TASK / REMINDER / EVENT / PLAY MUSIC   (FULL LOGIC)
                                    if let dict = apiResponse.data?.convertToDict,
                                       dict.isEmpty == false && apiResponse.needs_more_info == false{
                                        if apiResponse.intent == "add_task" {
                                            self.createTaskAPI(dict: dict) { result in
                                                switch result {
                                                case .success:
                                                    manager.resume(returning: apiResponse)
                                                case .failure(let error):
                                                    manager.resume(throwing: error)
                                                }
                                            }
                                        }
                                        
                                        else if apiResponse.intent == "add_reminder" {
                                            self.createReminderAPI(dict: dict) { result in
                                                switch result {
                                                case .success:
                                                    manager.resume(returning: apiResponse)
                                                case .failure(let error):
                                                    manager.resume(throwing: error)
                                                }
                                            }
                                        }
                                        else if apiResponse.intent == "add_event" {
                                            var eventDict = apiResponse.data
                                            eventDict?.end_date = apiResponse.data?.start_date
                                            eventDict?.end_time = "11:59 PM"
                                            eventDict?.end_epoch_time = self.convertToEpochTime(
                                                start_date: apiResponse.data?.start_date ?? "",
                                                start_Time: "11:59 PM"
                                            )
                                            self.createEventAPI(dict: eventDict?.convertToDict ?? [:]) { result in
                                                switch result {
                                                case .success:
                                                    manager.resume(returning: apiResponse)
                                                case .failure(let error):
                                                    manager.resume(throwing: error)
                                                }
                                            }
                                        }
                                        else if let intent = apiResponse.intent,
                                                ["play_song", "pause_song", "resume_song", "next_song", "previous_song"].contains(intent) {
                                            self.handleSpotifyCommand(intent: intent,songName: apiResponse.data?.song_title ?? "",artistName: apiResponse.data?.artist_name ?? "")
                                            manager.resume(returning: apiResponse)
                                            return
                                        }
                                        else if let intent = apiResponse.intent,
                                                ["light_on", "light_off", "light_dim", "light_bright","color_change"].contains(intent) {
                                            self.handleSmartLight(intent: intent, text: apiResponse.data?.light_name ?? "",colorCode: apiResponse.data?.color_hex ?? "")
                                            manager.resume(returning: apiResponse)
                                            return
                                        }
                                        else {
                                            manager.resume(throwing: APIError(errorDescription: "Service not available"))
                                        }
                                    } else {
                                        manager.resume(returning: apiResponse)
                                    }
                                case .failure(let error):
                                    manager.resume(throwing: APIError(errorDescription: error))
                                }
                            }
                    }
                } onCancel: {
                    manager.resume(throwing: CancellationError())
                }
            }
            
            // TIMEOUT TASK
            group.addTask {
                try await Task.sleep(for: .seconds(15))
                throw APIError(errorDescription: "Please try again error in the siri.")
            }
            
            guard let result = try await group.next() else {
                throw APIError(errorDescription: "Please try again error in the siri.")
            }
            
            group.cancelAll()
            return result
        }
    }
    
    // MARK: - FINAL SPOTIFY HANDLER
    func handleSpotifyCommand(intent: String, songName: String,artistName:String) {
        if CreateEventIntent.oneTime == false{
            CreateEventIntent.oneTime = true
            SpotifyManager.shared.assignAppRemote()
        }

        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            switch intent {
            case "play_song":
                SpotifyManager.shared.playFromAI(songName: songName, artistName: artistName)
                
            case "pause_song":
                SpotifyManager.shared.pausePlayback()
                
            case "resume_song":
                SpotifyManager.shared.startPlayback()
                
            case "next_song":
                SpotifyManager.shared.skipNext()
                
            case "previous_song":
                SpotifyManager.shared.skipPrevious()
                
            default:
                break
            }
        }
    }
    
    // MARK: - FINAL Smart Light
    func handleSmartLight(intent: String, text: String,colorCode:String = "") {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            switch intent {
            case "light_on":
                HomeKitManager.shared.setPower(true, match: text)
            case "light_off":
                HomeKitManager.shared.setPower(false, match: text)
            case "color_change":
                HomeKitManager.shared.setColor(color: UIColor(hex: colorCode), match: text)
            default:
                break
            }
        }
    }
    
    // MARK: - APIs
    func createTaskAPI(dict: [String: Any], completion: @escaping (Result<AddTaskModell, APIError>) -> Void) {
        VoiceCommandService.createTask(params: dict).request(t: AddTaskModell.self, showloader: false) { result in
            switch result {
            case .success(let res):
                if let data = res.data {
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .siriCommandDidSucceed, object: nil, userInfo: nil)
                    }

                    completion(.success(data))
                } else {
                    completion(.failure(APIError(errorDescription: "Please try again error in the siri.")))
                }
            case .failure(let error):
                completion(.failure(APIError(errorDescription: error)))
            }
        }
    }
    
    func createReminderAPI(dict: [String: Any], completion: @escaping (Result<AddTaskModell, APIError>) -> Void) {
        VoiceCommandService.createReminder(params: dict).request(t: AddTaskModell.self, showloader: false) { result in
            switch result {
            case .success(let res):
                if let data = res.data {
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .siriCommandDidSucceed, object: nil, userInfo: nil)
                    }
                    completion(.success(data))
                } else {
                    completion(.failure(APIError(errorDescription: "Please try again error in the siri.")))
                }
            case .failure(let error):
                completion(.failure(APIError(errorDescription: error)))
            }
        }
    }
    
    func createEventAPI(dict: [String: Any], completion: @escaping (Result<AddTaskModell, APIError>) -> Void) {
        VoiceCommandService.createEvent(params: dict).request(t: AddTaskModell.self, showloader: false) { result in
            switch result {
            case .success(let res):
                if let data = res.data {
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .siriCommandDidSucceed, object: nil, userInfo: nil)
                    }

                    completion(.success(data))
                } else {
                    completion(.failure(APIError(errorDescription: "Please try again error in the siri.")))
                }
            case .failure(let error):
                completion(.failure(APIError(errorDescription: error)))
            }
        }
    }
    
    func convertToEpochTime(start_date: String, start_Time: String) -> String? {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy hh:mm a"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        
        let dateTime = "\(start_date) \(start_Time)"
        
        if let date = formatter.date(from: dateTime) {
            return "\(Int(date.timeIntervalSince1970))"
        }
        return nil
    }
}


struct JarvisShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        return [
            AppShortcut(
                intent: CreateEventIntent(),
                phrases: [
                    "Talk to \(.applicationName)",
                    "Hey \(.applicationName)",
                    "Open \(.applicationName) assistant"
                ],
                shortTitle: "Jarvis",
                systemImageName: "brain"
            ),
            
            AppShortcut(
                intent: PlayMusicIntent(),
                phrases: [
                    "Play songs in \(.applicationName)"
                ],
                shortTitle: "Music",
                systemImageName: "play.circle"
            )
        ]
    }
}


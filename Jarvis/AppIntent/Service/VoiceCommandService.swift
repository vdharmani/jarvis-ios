//
//  VoiceCommand.swift
//  Jarvis
//
//  Created by dharmani on 02-03-2026.
//

enum VoiceCommandService: APIService {
    case jarvisCommand(params:[String:Any])
    case createTask(params:[String:Any])
    case createReminder(params:[String:Any])
    case createEvent(params:[String:Any])

    var path: String {
        switch self {
        case .jarvisCommand:
            return "http://161.97.132.85:8007/api/v1/parse-intent"
        case .createTask:
            return Constant.baseUrl + ApiName.addTask
        case .createReminder(params: let params):
            return Constant.baseUrl + ApiName.addReminder
        case .createEvent(params: let params):
            return Constant.baseUrl + ApiName.addEvent
        }
    }
    
    var resource: Resource {
        switch self {
        case .jarvisCommand(params: let params):
            return Resource(method: .POST, parameters: params)
        case .createTask(params: let params):
            return Resource(method: .POST, parameters: params)
        case .createReminder(params: let params):
            return Resource(method: .POST, parameters: params)
        case .createEvent(params: let params):
            return Resource(method: .POST, parameters: params)
        }
    }
}

//
//  FitnessService.swift
//  Jarvis
//
//  Created by dharmani on 29/01/26.
//

enum FitnessService: APIService {
    case setFitnessGoal(params:[String:Any])
    case setCurrentFitnessValue(params:[String:Any])


    var path: String {
        switch self {
        case .setFitnessGoal:
            return APIManager.BASE_API_URL + ("setFitnessGoalForAllType")
        case .setCurrentFitnessValue:
            return APIManager.BASE_API_URL + ("setCurrentValueForGoalForAllType")
        }
    }
    
    var resource: Resource {
        switch self {
        case .setFitnessGoal(params: let params):
            return Resource(method: .POST, parameters: params)
        case .setCurrentFitnessValue(params: let params):
            return Resource(method: .POST, parameters: params)
        }
    }
}

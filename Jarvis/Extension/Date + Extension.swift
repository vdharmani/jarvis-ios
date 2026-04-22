//
//  Date + Extension.swift
//  Jarvis
//
//  Created by Dev Dharmaniapps on 06/06/25.
//

import Foundation



enum TimeType {
    case current
    case endOfDay
}

extension Date {
    static func getTime(for type: TimeType) -> Date {
        let calendar = Calendar.current
        var date: Date
        
        switch type {
        case .current:
            date = Date()
        case .endOfDay:
            var components = calendar.dateComponents([.year, .month, .day], from: Date())
            components.hour = 23
            components.minute = 59
            components.second = 59
            date = calendar.date(from: components) ?? Date()
        }
        
        return date
    }
    
    static func getFormattedTime(for type: TimeType) -> String {
        let date = getTime(for: type)
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        return formatter.string(from: date)
    }
  
        static func getFormattedDate() -> String {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.string(from: Date())
        }
    

}






//
//  String + Extension.swift
//  Jarvis
//
//  Created by Dev Dharmaniapps on 06/06/25.
//

import Foundation


extension String {
    func toDateFormat(from inputFormat: String = "yyyy-MM-dd", to outputFormat: String = "dd MMM yyyy") -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = inputFormat
        
        guard let date = formatter.date(from: self) else { return "" }
        
        formatter.dateFormat = outputFormat
        return formatter.string(from: date)
    }

    
}

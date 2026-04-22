//
//  Encodable.swift
//  Kleidn
//
//  Created by dharmani on 11/11/25.
//

import Foundation


extension Encodable {
    
    var convertToDict: [String:AnyObject] {
        let jsonEncoder = JSONEncoder()
        jsonEncoder.outputFormatting = .prettyPrinted
        do {
            let jsonData = try jsonEncoder.encode(self)
            let dictonary =  try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String:AnyObject]
            return dictonary ?? [:]
        } catch {
            return [:]
        }
    }
    
    var convertToData: Data? {
        let jsonEncoder = JSONEncoder()
        jsonEncoder.outputFormatting = .prettyPrinted
        do {
            let jsonData = try jsonEncoder.encode(self)
            return jsonData
        } catch {
            return nil
        }
    }
    
    var convertToString: String? {
        let jsonEncoder = JSONEncoder()
        jsonEncoder.outputFormatting = .prettyPrinted
        do {
            let jsonData = try jsonEncoder.encode(self)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            return nil
        }
    }
    
}

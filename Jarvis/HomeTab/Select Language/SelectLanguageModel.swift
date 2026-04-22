//
//  SelectLanguageModel.swift
//  Jarvis
//
//  Created by Dharmani Apps on 14/04/25.
//

import Foundation

// MARK: - Welcome
struct SelectLanguageModel: Codable {
    var code, status: Int?
    var message: String?
    var data: SelectLanguageData?
}

// MARK: - DataClass
struct SelectLanguageData: Codable {
    var supportedLangs, otherLangs: [Lang]?

    enum CodingKeys: String, CodingKey {
        case supportedLangs = "supported_langs"
        case otherLangs = "other_langs"
    }
}

// MARK: - Lang
struct Lang: Codable {
    var id: Int?
    var name, country, countryCode: String?
    var isSupport, isSelected: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, country
        case countryCode = "country_code"
        case isSupport = "is_support"
        case isSelected = "is_selected"
    }
}

//MARK: SelectLang Model
struct SelectLangModel: Codable {
    var code, status: Int?
    var message: String?
    var data: SelectLangData?
}

// MARK: - DataClass
struct SelectLangData: Codable {
    var id: Int?
    var name, country, countryCode: String?
    var isSupport, isSelected: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, country
        case countryCode = "country_code"
        case isSupport = "is_support"
        case isSelected = "is_selected"
    }
}

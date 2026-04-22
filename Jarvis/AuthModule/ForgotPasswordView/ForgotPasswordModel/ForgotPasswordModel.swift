//
//  ForgotPasswordModel.swift
//  Jarvis
//
//  Created by dr mac on 17/02/25.
//

import Foundation
struct ForgotPasswordModel: Codable {
    var code, status: Int?
    var message: String?
    var data: String?
}

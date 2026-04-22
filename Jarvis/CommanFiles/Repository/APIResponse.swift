//
//  PageResponse.swift
//  Mana
//
//  Created by dr mac on 27/12/22.
//  Copyright © 2021 Gurdeep singh. All rights reserved.
//

import Foundation

struct APIResponse<T:Codable>: Codable {
    var code:Int?
    var status: Int?
    var data: T?
    var message: String?
    var reply_text:String?
    var needs_more_info:Bool?
    var intent:String?

}

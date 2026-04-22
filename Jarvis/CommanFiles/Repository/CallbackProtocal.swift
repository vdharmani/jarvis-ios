//
//  CallbackProtocal.swift
//  Mana
//
//  Created by apple on 14/01/25.
//

import Foundation

enum CallbackProtocal<T> {
    case onSuccess(data: T?)
    case onFailure(error: String)
}

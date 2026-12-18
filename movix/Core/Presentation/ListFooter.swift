//
//  ListFooter.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

enum ListFooter: Equatable, Sendable {
    case none
    case loading
    case error(message: String)
}

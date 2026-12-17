//
//  Page.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

struct Page<Item: Decodable & Sendable>: Decodable, Sendable {
    
    let page: Int
    let results: [Item]
    let totalPages: Int
    
    private static var maxPage: Int { 500 }
    
    var nextPage: Int? {
        page < min(totalPages, Self.maxPage) ? page + 1 : nil
    }
}

//
//  Genre.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import Foundation

struct Genre: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let name: String
}

struct GenreListResponse: Decodable, Sendable {
    let genres: [Genre]
}


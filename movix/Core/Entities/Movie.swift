//
//  Movie.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

struct Movie: Decodable, Hashable, Identifiable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let releaseDate: String?
    let voteAverage: Double
}



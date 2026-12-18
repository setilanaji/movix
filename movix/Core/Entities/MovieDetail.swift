//
//  MovieDetail.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

struct MovieDetail: Decodable, Equatable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let tagline: String?
    let releaseDate: String?
    let runtime: Int?
    let voteAverage: Double
    let voteCount: Int
    let genres: [Genre]
    let posterPath: String?
    let backdropPath: String?
    let videos: VideoList
}

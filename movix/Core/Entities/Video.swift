//
//  Video.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

struct Video: Decodable, Hashable, Sendable {
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool

    var youTubeURL: URL? {
        guard site == "YouTube" else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
}

struct VideoList: Decodable, Equatable, Sendable {
    let results: [Video]

    var trailer: Video? {
        let youTube = results.filter { $0.site == "YouTube" }
        
        return youTube.first { $0.type == "Trailer" && $0.official }
        ?? youTube.first { $0.type == "Trailer" }
        ?? youTube.first { $0.type == "Teaser" }
    }
}

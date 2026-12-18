//
//  TMDBImage.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

enum TMDBImage {
    static func posterURL(path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w342" + path)
    }
    
    static func backdropURL(path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w780" + path)
    }
}

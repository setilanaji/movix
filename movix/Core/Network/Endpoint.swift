//
//  Endpoint.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//


import Foundation

struct Endpoint: Equatable, Sendable {
    let path: String
    var queryItems: [URLQueryItem] = []
    
    func url(baseURL: URL) -> URL? {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else { return nil }
        components.queryItems = queryItems.isEmpty ? nil : queryItems
        return components.url
    }
}

extension Endpoint {
    static let genres = Endpoint(
        path: "3/genre/movie/list",
        queryItems: [URLQueryItem(name: "language", value: "en-US")]
    )
    
    static func movieDetail(id: Int) -> Endpoint {
        Endpoint(
            path: "3/movie/\(id)",
            queryItems: [URLQueryItem(name: "append_to_response", value: "videos")]
        )
    }
    
    static func discoverMovies(genreID: Int, page: Int) -> Endpoint {
        Endpoint(
            path: "3/discover/movie",
            queryItems: [
                URLQueryItem(name: "with_genres", value: String(genreID)),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "sort_by", value: "popularity.desc"),
                URLQueryItem(name: "include_adult", value: "false")
            ]
        )
    }
    
    static func reviews(movieID: Int, page: Int) -> Endpoint {
        Endpoint(
            path: "3/movie/\(movieID)/reviews",
            queryItems: [
                URLQueryItem(name: "page", value: String(page))
            ]
        )
    }
    
    static func videos(movieID: Int) -> Endpoint {
        Endpoint(path: "3/movie/\(movieID)/videos")
    }
}

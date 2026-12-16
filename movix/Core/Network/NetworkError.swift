//
//  NetworkError.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import Foundation

enum NetworkError: Error, Equatable, Sendable {
    case missingAPIKey
    case invalidURL
    case noInternet
    case timeout
    case unauthorized
    case notFound
    case server(statusCode: Int)
    case decoding
    case unknown
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            "The TMDB API key is missing. Add it to Config/Secrets.xcconfig (see README)."
        case .invalidURL:
            "Something went wrong building the request."
        case .noInternet:
            "You're offline. Check your connection and try again."
        case .timeout:
            "The server took too long to respond. Please try again."
        case .unauthorized:
            "The TMDB API key was rejected. Check that it's correct."
        case .notFound:
            "We couldn't find what you were looking for."
        case .server(let statusCode):
            "The server had a problem (error \(statusCode)). Please try again later."
        case .decoding:
            "We received data we couldn't read."
        case .unknown:
            "Something went wrong. Please try again."
        }
    }
}

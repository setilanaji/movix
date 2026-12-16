//
//  APIClient.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import Foundation

protocol APIClientProtocol: Sendable {
    func request<Response: Decodable & Sendable>(
        _ endpoint: Endpoint,
        as type: Response.Type
    ) async throws -> Response
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let baseURL: URL
    private let accessToken: String?
    
    init(
        session: URLSession = .shared,
        baseURL: URL = URL(string: "https://api.themoviedb.org")!,
        accessToken: String?
    ) {
        self.session = session
        self.baseURL = baseURL
        self.accessToken = accessToken
    }
    
    func request<Response>(
        _ endpoint: Endpoint,
        as type: Response.Type
    ) async throws -> Response where Response : Decodable, Response : Sendable {
        guard let token = accessToken, !token.isEmpty  else { throw NetworkError.missingAPIKey }
        guard let url = endpoint.url(baseURL: baseURL) else { throw NetworkError.invalidURL }
        
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw Self.map(error)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw NetworkError.unknown
        }
        
        guard let http = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        
        switch http.statusCode {
        case 200 ..< 300: break
        case 401: throw NetworkError.unauthorized
        case 404: throw NetworkError.notFound
        default: throw NetworkError.server(statusCode: http.statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw NetworkError.decoding
        }
    }
    
    private static func map(_ error: URLError) -> Error {
        return switch error.code {
        case .cancelled: CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed: NetworkError.noInternet
        case .timedOut: NetworkError.timeout
        default:
            NetworkError.unknown
        }
    }
    
    
}

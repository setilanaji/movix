//
//  StubAPIClient.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
@testable import movix

final class StubAPIClient: APIClientProtocol, @unchecked Sendable {
    var response: Result<any Sendable, any Error>
    private(set) var requestedEndpoints: [Endpoint] = []

    init(response: Result<any Sendable, any Error>) {
        self.response = response
    }

    func request<Response: Decodable & Sendable>(
        _ endpoint: Endpoint,
        as type: Response.Type
    ) async throws -> Response {
        requestedEndpoints.append(endpoint)
        guard let value = try response.get() as? Response else {
            throw NetworkError.decoding
        }
        return value
    }
}

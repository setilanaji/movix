//
//  APIClientTest.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("APIClient", .serialized)
struct APIClientTests {
    private let baseURL = URL(string: "https://api.example.com")!
    
    init() { StubURLProtocol.reset() }
    
    private func makeClient(token: String? = "test-token") -> APIClient {
        APIClient(session: StubURLProtocol.makeSession(), baseURL: baseURL, accessToken: token)
    }
    
    private func respond(status: Int, body: String) {
        StubURLProtocol.handler = { request in
            (HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!, Data(body.utf8))
        }
    }
    
    // MARK: Positive
    
    @Test func decodeSuccessfulResponseAndSendsBearerToken() async throws {
        respond(
            status: 200,
            body: #"{"genres":[{"id":33,"name":"Action"}]}"#
        )
        
        let response = try await makeClient().request(.genres, as: GenreListResponse.self)
        
        #expect(response.genres == [Genre(id: 33, name: "Action")])
        let request = try #require(StubURLProtocol.lastRequest)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
        #expect(request.url?.absoluteString == "https://api.example.com/3/genre/movie/list?language=en-US")
    }
    
    // MARK: Negative
    
    @Test func missingTokenFailsWithoutCallingNetwork() async {
        await #expect(throws: NetworkError.missingAPIKey) {
            try await makeClient(token: nil).request(.genres, as: GenreListResponse.self)
        }
        #expect(StubURLProtocol.lastRequest == nil)
    }
    
    @Test(arguments: [
        (401, NetworkError.unauthorized),
        (404, NetworkError.notFound),
        (500, NetworkError.server(statusCode: 500))
    ])
    func mapsHTTPStatusCodes(status: Int, expected: NetworkError) async {
        respond(status: status, body: "{}")
        await #expect(throws: expected) {
            try await makeClient().request(.genres, as: GenreListResponse.self)
        }
    }
    
    @Test func `malformedJSONIsADecodingError`() async throws {
        respond(status: 200, body: #"{"unexpected": true}"#)
        await #expect(throws: NetworkError.decoding) {
            try await makeClient().request(.genres, as: GenreListResponse.self)
        }
    }
    
    @Test(arguments: [
        (URLError.Code.notConnectedToInternet, NetworkError.noInternet),
        (URLError.Code.timedOut, NetworkError.timeout),
        (URLError.Code.badServerResponse, NetworkError.unknown)
    ])
    func `mapsTransportErrors`(code: URLError.Code, expected: NetworkError) async {
        StubURLProtocol.handler = { _ in throw URLError(code) }
        await #expect(throws: expected) {
            try await makeClient().request(.genres, as: GenreListResponse.self)
        }
    }
}

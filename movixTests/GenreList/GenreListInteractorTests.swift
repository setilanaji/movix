//
//  GenreListInteractorTests.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("GenreListInteractor")
struct GenreListInteractorTests {
    @Test func returnsGenresSortedByName() async throws {
        let api = StubAPIClient(response:
                .success(
                    GenreListResponse(genres: [
                        Genre(id: 1, name: "Action"),
                        Genre(id: 2, name: "Sci-fi"),
                        Genre(id: 3, name: "Animation"),
                        Genre(id: 4, name: "Adventure")
                    ])
                ))
        
        let interactor = GenreListInteractor(apiClient: api)
        
        let genres = try await interactor.fetchGenres()
        
        #expect(genres.map(\.name) == ["Action", "Adventure", "Animation", "Sci-fi"])
        #expect(api.requestedEndpoints == [.genres])
    }
    
    @Test func passesNetworkErrorsThrough() async {
        let api = StubAPIClient(response: .failure(NetworkError.unauthorized))
        let interactor = GenreListInteractor(apiClient: api)
        
        await #expect(throws: NetworkError.unauthorized) {
            try await interactor.fetchGenres()
        }
    }
}

//
//  MovieListInteractorTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("MovieListInteractor")
struct MovieListInteractorTests {
    @Test func `requestTheGivenGenreAndPage`() async throws {
        let movie = Movie(
            id: 400,
            title: "Joker",
            overview: "Good.",
            posterPath: nil,
            releaseDate: nil,
            voteAverage: 9.3
        )
        let api = StubAPIClient(response: .success(Page<Movie>(
            page: 3,
            results: [movie],
            totalPages: 5))
        )
        let interactor = MovieListInteractor(apiClient: api)
        let page = try await interactor.fetchMovies(genreID: 24, page: 3)
        
        #expect(page.results == [movie])
        #expect(page.nextPage == 4)
        #expect(api.requestedEndpoints == [.discoverMovies(genreID: 24, page: 3)])
    }
    
    @Test func `passesNetworkErrorsThrough`() async {
        let api = StubAPIClient(response: .failure(NetworkError.timeout))
        let interactor = MovieListInteractor(apiClient: api)
        
        await #expect(throws: NetworkError.timeout) {
            try await interactor.fetchMovies(genreID: 29, page: 1)
        }
    }
}

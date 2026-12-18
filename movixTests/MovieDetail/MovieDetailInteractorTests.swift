//
//  MovieDetailInteractorTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("MovieDetailInteractor")
struct MovieDetailInteractorTests {
    @Test func requestsTheDetailOfTheMovie() async throws {
        let detail = MovieDetail.fixture()
        let api = StubAPIClient(response: .success(detail))

        let result = try await MovieDetailInteractor(apiClient: api).fetchDetail(movieID: 550)

        #expect(result == detail)
        #expect(api.requestedEndpoints == [.movieDetail(id: 550)])
    }

    @Test func passesNetworkErrorsThrough() async {
        let api = StubAPIClient(response: .failure(NetworkError.notFound))

        await #expect(throws: NetworkError.notFound) {
            try await MovieDetailInteractor(apiClient: api).fetchDetail(movieID: 1)
        }
    }
}

extension MovieDetail {

    static func fixture(
        tagline: String? = "Mischief. Mayhem. Soap.",
        releaseDate: String? = "1999-10-15",
        runtime: Int? = 139,
        voteAverage: Double = 8.438,
        voteCount: Int = 120,
        genres: [Genre] = [Genre(id: 18, name: "Drama"), Genre(id: 53, name: "Thriller")],
        overview: String = "Soap.",
        videos: [Video] = [Video(key: "abc", name: "Trailer", site: "YouTube", type: "Trailer", official: true)]
    ) -> MovieDetail {
        MovieDetail(
            id: 550, title: "Fight Club", overview: overview, tagline: tagline,
            releaseDate: releaseDate, runtime: runtime, voteAverage: voteAverage, voteCount: voteCount,
            genres: genres, posterPath: "/poster.jpg", backdropPath: "/backdrop.jpg",
            videos: VideoList(results: videos)
        )
    }
}

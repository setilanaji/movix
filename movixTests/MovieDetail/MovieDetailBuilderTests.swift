//
//  MovieDetailBuilderTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("MovieDetailBuilder")
struct MovieDetailBuilderTests {
    private let movie = Movie(id: 550, title: "Fight Club", overview: "", posterPath: nil, releaseDate: "1999-10-15", voteAverage: 8.4)

    @Test func buildsTheDetailScreenTitledWithTheMovie() {
        let api = StubAPIClient(response: .success(MovieDetail.fixture()))

        let screen = MovieDetailBuilder.build(movie: movie, apiClient: api)

        #expect(screen is MovieDetailViewController)
        #expect(screen.title == "Fight Club")
    }

    @Test func moduleIsFreeWhenTheScreenCloses() {
        let api = StubAPIClient(response: .success(MovieDetail.fixture()))
        weak var weakScreen: UIViewController?

        autoreleasepool {
            let screen = MovieDetailBuilder.build(movie: movie, apiClient: api)
            screen.loadViewIfNeeded()
            weakScreen = screen
        }

        #expect(weakScreen == nil)
    }
}

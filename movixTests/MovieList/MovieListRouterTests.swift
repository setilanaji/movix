//
//  MovieListRouterTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("MovieListRouter")
struct MovieListRouterTests {
    @Test func showDetailPushesTheMovieDetailScreen() {
        let root = UIViewController()
        let navigationController = UINavigationController(rootViewController: root)
        let router = MovieListRouter(apiClient: StubAPIClient(response: .success(MovieDetail.fixture())))
        router.viewController = root

        router.showDetail(for: Movie(id: 550, title: "Fight Club", overview: "", posterPath: nil, releaseDate: nil, voteAverage: 8.4))

        #expect(navigationController.viewControllers.count == 2)
        #expect(navigationController.topViewController is MovieDetailViewController)
        #expect(navigationController.topViewController?.title == "Fight Club")
    }
}

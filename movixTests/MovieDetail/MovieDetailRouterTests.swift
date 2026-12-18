//
//  MovieDetailRouterTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("MovieDetailRouter")
struct MovieDetailRouterTests {
    
    private let api = StubAPIClient(response: .success(Page<Review>(page: 1, results: [], totalPages: 0)))
    
    @Test func openTrailerHandsTheURLToTheSystem() throws {
        var openedURLs: [URL] = []
        let router = MovieDetailRouter(apiClient: api, openURL: { openedURLs.append($0) })
        let url = try #require(URL(string: "https://www.youtube.com/watch?v=abc"))

        router.openTrailer(url)

        #expect(openedURLs == [url])
    }

    @Test func showReviewsPushesTheReviewsScreen() {
        let root = UIViewController()
        let navigationController = UINavigationController(rootViewController: root)
        let router = MovieDetailRouter(apiClient: api, openURL: { _ in })
        router.viewController = root

        router.showReviews(movieID: 550, title: "Fight Club")

        #expect(navigationController.topViewController is ReviewListViewController)
        #expect(navigationController.viewControllers.count == 2)
        #expect(navigationController.topViewController?.title == "Reviews")
    }
}

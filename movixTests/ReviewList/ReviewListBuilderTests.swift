//
//  ReviewListBuilderTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("ReviewListBuilder")
struct ReviewListBuilderTests {
    private let api = StubAPIClient(response: .success(Page<Review>(page: 1, results: [], totalPages: 0)))

    @Test func buildsTheReviewsScreen() {
        let screen = ReviewListBuilder.build(movieID: 550, movieTitle: "Fight Club", apiClient: api)

        #expect(screen is ReviewListViewController)
        #expect(screen.title == "Reviews")
    }

    @Test func moduleIsFreeWhenTheScreenCloses() {
        weak var weakScreen: UIViewController?

        autoreleasepool {
            let screen = ReviewListBuilder.build(movieID: 550, movieTitle: "Fight Club", apiClient: api)
            screen.loadViewIfNeeded()
            weakScreen = screen
        }

        #expect(weakScreen == nil)
    }
}

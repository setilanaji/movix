//
//  ReviewListInteractorTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("ReviewListInteractor")
struct ReviewListInteractorTests {
    @Test func requestsTheReviewsPageOfTheMovie() async throws {
        let api = StubAPIClient(response: .success(Page(page: 2, results: [Review.fixture()], totalPages: 4)))
        let interactor = ReviewListInteractor(apiClient: api)

        let page = try await interactor.fetchReviews(movieID: 550, page: 2)

        #expect(page.results == [Review.fixture()])
        #expect(api.requestedEndpoints == [.reviews(movieID: 550, page: 2)])
    }

    @Test func passesNetworkErrorsThrough() async {
        let api = StubAPIClient(response: .failure(NetworkError.noInternet))
        let interactor = ReviewListInteractor(apiClient: api)

        await #expect(throws: NetworkError.noInternet) {
            try await interactor.fetchReviews(movieID: 550, page: 1)
        }
    }
}

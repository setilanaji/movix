//
//  ReviewListMocks.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
@testable import movix

final class MockReviewListInteractor: ReviewListInteractorProtocol, @unchecked Sendable {
    var results: [Int: Result<Page<Review>, any Error>]
    private(set) var requests: [(movieID: Int, page: Int)] = []

    var requestedPages: [Int] { requests.map(\.page) }

    init(results: [Int: Result<Page<Review>, any Error>]) {
        self.results = results
    }

    func fetchReviews(movieID: Int, page: Int) async throws -> Page<Review> {
        requests.append((movieID, page))
        guard let result = results[page] else { throw NetworkError.notFound }
        return try result.get()
    }
}

@MainActor
final class MockReviewListView: ReviewListViewProtocol {
    private(set) var renderedStates: [ViewState<ReviewListContent>] = []

    var lastContent: ReviewListContent? {
        guard case .loaded(let content) = renderedStates.last else { return nil }
        return content
    }

    func render(_ state: ViewState<ReviewListContent>) {
        renderedStates.append(state)
    }
}

extension Review {
    /// A typical review. Change one field with the parameters to test a case.
    static func fixture(
        id: String = "r1",
        author: String = "Gimly",
        rating: Double? = 9,
        content: String = "Great film.",
        createdAt: String = "2019-04-23T22:40:39Z"
    ) -> Review {
        Review(id: id, author: author, authorDetails: AuthorDetails(rating: rating), content: content, createdAt: createdAt)
    }
}

@MainActor
final class MockReviewListPresenter: ReviewListPresenterProtocol {
    let title = "Reviews"
    private(set) var viewDidLoadCount = 0

    func viewDidLoad() { viewDidLoadCount += 1 }
    func didPullToRefresh() {}
    func didTapRetry() {}
    func didScrollNearEnd() {}
    func didTapRetryNextPage() {}
}

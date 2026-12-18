//
//  ReviewListPresenterTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@MainActor
@Suite("ReviewListPresenter")
struct ReviewListPresenterTests {
    private typealias SUT = (presenter: ReviewListPresenter, view: MockReviewListView, interactor: MockReviewListInteractor)

    private func makeSUT(
        _ results: [Int: Result<Page<Review>, any Error>],
        timeZone: TimeZone = TimeZone(identifier: "UTC")!
    ) -> SUT {
        let interactor = MockReviewListInteractor(results: results)
        let view = MockReviewListView()
        let presenter = ReviewListPresenter(
            movieID: 550,
            movieTitle: "Fight Club",
            interactor: interactor,
            locale: Locale(identifier: "en_US"),
            timeZone: timeZone
        )
        presenter.view = view
        return (presenter, view, interactor)
    }

    private func page(_ number: Int, ids: [String], of totalPages: Int) -> Result<Page<Review>, any Error> {
        .success(Page(page: number, results: ids.map { Review.fixture(id: $0) }, totalPages: totalPages))
    }

    private func page(with review: Review) -> Result<Page<Review>, any Error> {
        .success(Page(page: 1, results: [review], totalPages: 1))
    }

    private func loadFirstPage(_ sut: SUT) async {
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
    }

    private func scrollNearEnd(_ sut: SUT) async {
        sut.presenter.didScrollNearEnd()
        await sut.presenter.loadTask?.value
    }

    // MARK: First page

    @Test func showsLoadingThenFormattedReviews() async {
        let sut = makeSUT([1: page(1, ids: ["r1"], of: 1)])

        await loadFirstPage(sut)

        #expect(sut.presenter.title == "Reviews")
        #expect(sut.interactor.requests.map(\.movieID) == [550])
        #expect(sut.view.renderedStates == [
            .loading,
            .loaded(ReviewListContent(
                reviews: [ReviewViewModel(id: "r1", author: "Gimly", rating: "★ 9/10", date: "Apr 23, 2019", content: "Great film.")],
                footer: .none
            )),
        ])
    }

    @Test func noReviewsShowsEmptyStateNamingTheMovie() async {
        let sut = makeSUT([1: page(1, ids: [], of: 0)])

        await loadFirstPage(sut)

        #expect(sut.view.renderedStates.last == .empty(message: "No reviews for Fight Club yet."))
    }

    @Test func firstPageFailureShowsFullScreenError() async {
        let sut = makeSUT([1: .failure(NetworkError.noInternet)])

        await loadFirstPage(sut)

        #expect(sut.view.renderedStates.last == .error(message: NetworkError.noInternet.errorDescription!))
    }

    // MARK: Infinite scrolling

    @Test func scrollingNearEndAddsTheNextPageOnce() async {
        let sut = makeSUT([1: page(1, ids: ["a", "b"], of: 2), 2: page(2, ids: ["c"], of: 2)])
        await loadFirstPage(sut)

        sut.presenter.didScrollNearEnd()
        sut.presenter.didScrollNearEnd()
        #expect(sut.view.lastContent?.footer == .loading)
        await sut.presenter.loadTask?.value

        #expect(sut.interactor.requestedPages == [1, 2])
        #expect(sut.view.lastContent?.reviews.map(\.id) == ["a", "b", "c"])
        #expect(sut.view.lastContent?.footer == ListFooter.none)
    }

    @Test func lastPageStopsLoading() async {
        let sut = makeSUT([1: page(1, ids: ["a"], of: 1)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)

        #expect(sut.interactor.requestedPages == [1])
    }

    @Test func reviewsRepeatedOnTheNextPageAreSkipped() async {
        let sut = makeSUT([1: page(1, ids: ["a", "b"], of: 2), 2: page(2, ids: ["b", "c"], of: 2)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)

        #expect(sut.view.lastContent?.reviews.map(\.id) == ["a", "b", "c"])
    }

    @Test func nextPageFailureKeepsReviewsAndCanBeRetried() async {
        let sut = makeSUT([1: page(1, ids: ["a"], of: 2), 2: .failure(NetworkError.timeout)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)
        #expect(sut.view.lastContent?.reviews.map(\.id) == ["a"])
        #expect(sut.view.lastContent?.footer == .error(message: NetworkError.timeout.errorDescription!))

        sut.interactor.results[2] = page(2, ids: ["b"], of: 2)
        sut.presenter.didTapRetryNextPage()
        await sut.presenter.loadTask?.value
        #expect(sut.view.lastContent?.reviews.map(\.id) == ["a", "b"])
    }

    @Test func pullToRefreshStartsAgainWithoutTheSpinner() async {
        let sut = makeSUT([1: page(1, ids: ["a"], of: 2), 2: page(2, ids: ["b"], of: 2)])
        await loadFirstPage(sut)
        await scrollNearEnd(sut)

        sut.presenter.didPullToRefresh()
        await sut.presenter.loadTask?.value

        #expect(sut.interactor.requestedPages == [1, 2, 1])
        #expect(sut.view.lastContent?.reviews.map(\.id) == ["a"])
        #expect(sut.view.renderedStates.filter { $0 == .loading }.count == 1)
    }

    // MARK: Formatting

    @Test func reviewWithoutRatingOrReadableDateHidesThem() async throws {
        let sut = makeSUT([1: page(with: .fixture(rating: nil, createdAt: "yesterday"))])

        await loadFirstPage(sut)

        let review = try #require(sut.view.lastContent?.reviews.first)
        #expect(review.rating == nil)
        #expect(review.date == nil)
    }

    @Test(arguments: [(7.5, "★ 7.5/10"), (10, "★ 10/10"), (0.5, "★ 0.5/10")])
    func ratingFormatting(rating: Double, expected: String) async throws {
        let sut = makeSUT([1: page(with: .fixture(rating: rating))])

        await loadFirstPage(sut)

        #expect(try #require(sut.view.lastContent?.reviews.first).rating == expected)
    }

    @Test(arguments: [("UTC", "Apr 23, 2019"), ("Asia/Jakarta", "Apr 24, 2019")])
    func dateUsesTheReadersTimeZone(zone: String, expected: String) async throws {
        let sut = makeSUT([1: page(with: .fixture(createdAt: "2019-04-23T22:40:39Z"))], timeZone: TimeZone(identifier: zone)!)

        await loadFirstPage(sut)

        #expect(try #require(sut.view.lastContent?.reviews.first).date == expected)
    }

    @Test func dateWithFractionalSecondsIsUnderstood() async throws {
        let sut = makeSUT([1: page(with: .fixture(createdAt: "2018-06-09T17:51:53.359Z"))])

        await loadFirstPage(sut)

        #expect(try #require(sut.view.lastContent?.reviews.first).date == "Jun 9, 2018")
    }

    @Test func contentIsCleanedUp() async throws {
        let sut = makeSUT([1: page(with: .fixture(content: "  <em>Great</em> film.\r\nLoved it.\n "))])

        await loadFirstPage(sut)

        #expect(try #require(sut.view.lastContent?.reviews.first).content == "Great film.\nLoved it.")
    }

    @Test func blankAuthorIsAnonymous() async throws {
        let sut = makeSUT([1: page(with: .fixture(author: "  "))])

        await loadFirstPage(sut)

        #expect(try #require(sut.view.lastContent?.reviews.first).author == "Anonymous")
    }
}

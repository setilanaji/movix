//
//  MovieDetailPresenterTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@MainActor
@Suite("MovieDetailPresenter")
struct MovieDetailPresenterTests {
    private typealias SUT = (
        presenter: MovieDetailPresenter,
        view: MockMovieDetailView,
        interactor: MockMovieDetailInteractor,
        router: MockMovieDetailRouter
    )

    private let movie = Movie(id: 550, title: "Fight Club", overview: "", posterPath: nil, releaseDate: nil, voteAverage: 8.4)

    private func makeSUT(_ result: Result<MovieDetail, any Error>) -> SUT {
        let interactor = MockMovieDetailInteractor(result: result)
        let router = MockMovieDetailRouter()
        let view = MockMovieDetailView()
        let presenter = MovieDetailPresenter(movie: movie, interactor: interactor, router: router)
        presenter.view = view
        return (presenter, view, interactor, router)
    }

    private func load(_ sut: SUT) async {
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
    }

    @Test func showsLoadingThenFormattedDetail() async {
        let sut = makeSUT(.success(.fixture()))

        await load(sut)

        #expect(sut.view.renderedStates == [
            .loading,
            .loaded(MovieDetailViewModel(
                title: "Fight Club",
                tagline: "Mischief. Mayhem. Soap.",
                info: "1999 · 2h 19m · Drama, Thriller",
                rating: "★ 8.4 · 120 votes",
                overview: "Soap.",
                posterURL: URL(string: "https://image.tmdb.org/t/p/w342/poster.jpg"),
                backdropURL: URL(string: "https://image.tmdb.org/t/p/w780/backdrop.jpg"),
                hasTrailer: true
            ))
        ])
        #expect(sut.interactor.requestedIDs == [550])
    }

    @Test(arguments: [
        (139, "2h 19m"),
        (120, "2h"),
        (45, "45m"),
        (0, nil),
    ] as [(Int?, String?)])
    func runtimeFormatting(minutes: Int?, expected: String?) async throws {
        // No year and no genres, so `info` is only the runtime
        let sut = makeSUT(.success(.fixture(releaseDate: nil, runtime: minutes, genres: [])))

        await load(sut)

        let viewModel = try #require(sut.view.lastViewModel)
        #expect(viewModel.info == (expected ?? ""))
    }

    // MARK: Loading

    @Test func titleIsKnownBeforeLoading() {
        let sut = makeSUT(.success(.fixture()))
        #expect(sut.presenter.title == "Fight Club")
    }

    @Test func upcomingMovieHidesWhatIsUnknown() async throws {
        let sut = makeSUT(.success(.fixture(
            tagline: "", releaseDate: "", runtime: 0, voteAverage: 0, voteCount: 0,
            genres: [], overview: "", videos: []
        )))

        await load(sut)

        let viewModel = try #require(sut.view.lastViewModel)
        #expect(viewModel.tagline == nil)
        #expect(viewModel.info == "")
        #expect(viewModel.rating == "No ratings yet")
        #expect(viewModel.overview == "No overview available yet.")
        #expect(viewModel.hasTrailer == false)
    }

    @Test func oneVoteIsSingular() async throws {
        let sut = makeSUT(.success(.fixture(voteAverage: 6, voteCount: 1)))

        await load(sut)

        #expect(try #require(sut.view.lastViewModel).rating == "★ 6.0 · 1 vote")
    }

    // MARK: Errors

    @Test func failureShowsTheErrorMessage() async {
        let sut = makeSUT(.failure(NetworkError.notFound))

        await load(sut)

        #expect(sut.view.renderedStates == [.loading, .error(message: NetworkError.notFound.errorDescription!)])
    }

    @Test func retryLoadsAgain() async {
        let sut = makeSUT(.failure(NetworkError.noInternet))
        await load(sut)

        sut.interactor.result = .success(.fixture())
        sut.presenter.didTapRetry()
        await sut.presenter.loadTask?.value

        #expect(sut.interactor.requestedIDs == [550, 550])
        #expect(sut.view.lastViewModel?.title == "Fight Club")
    }

    // MARK: Navigation

    @Test func tappingTrailerOpensItOnYouTube() async {
        let sut = makeSUT(.success(.fixture()))
        await load(sut)

        sut.presenter.didTapTrailer()

        #expect(sut.router.openedTrailers == [URL(string: "https://www.youtube.com/watch?v=abc")!])
    }

    @Test func tappingTrailerBeforeLoadingDoesNothing() {
        let sut = makeSUT(.success(.fixture()))

        sut.presenter.didTapTrailer()

        #expect(sut.router.openedTrailers.isEmpty)
    }

    @Test func tappingReviewsShowsThisMoviesReviews() {
        let sut = makeSUT(.success(.fixture()))

        sut.presenter.didTapReviews()

        #expect(sut.router.shownReviews.map(\.movieID) == [550])
        #expect(sut.router.shownReviews.map(\.title) == ["Fight Club"])
    }
}

//
//  MovieListPresenterTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation
import Testing
@testable import movix

@MainActor
@Suite("MovieListPresenter")
struct MovieListPresenterTests {
    private typealias SUT = (
        presenter: MovieListPresenter,
        view: MockMovieListView,
        interactor: MockMovieListInteractor,
        router: MockMovieListRouter
    )
    
    private func makeSUT(_ results: [Int: Result<Page<Movie>, any Error>]) -> SUT {
        let interactor = MockMovieListInteractor(results: results)
        let router = MockMovieListRouter()
        let view = MockMovieListView()
        let presenter = MovieListPresenter(
            genre: Genre(id: 28, name: "Action"), interactor: interactor, router: router
        )
        presenter.view = view
        return (presenter, view, interactor, router)
    }
    
    private func movie(_ id: Int) -> Movie {
        Movie(
            id: id,
            title: "Movie \(id)",
            overview: "",
            posterPath: "/\(id).jpg",
            releaseDate: "2020-01-31",
            voteAverage: 7.5
        )
    }
    private func page(_ number: Int, ids: [Int], of totalPages: Int) -> Result<Page<Movie>, any Error> {
        .success(Page(page: number, results: ids.map(movie), totalPages: totalPages))
    }
    
    private func loadFirstPage(_ sut: SUT) async {
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
    }
    
    private func scrollNearEnd(_ sut: SUT) async {
        sut.presenter.didScrollNearEnd()
        await sut.presenter.loadTask?.value
    }
    
    // An example. The others follow the same shape.
    @Test func scrollingNearEndAddsTheNextPage() async {
        let sut = makeSUT([1: page(1, ids: [1, 2], of: 2), 2: page(2, ids: [3], of: 2)])
        await loadFirstPage(sut)
        await scrollNearEnd(sut)

        #expect(sut.interactor.requestedPages == [1, 2])
        #expect(sut.view.lastContent?.movies.map(\.id) == [1, 2, 3])
        #expect(sut.view.lastContent?.footer == ListFooter.none)
    }
    
    // MARK: First page

    @Test func firstPageShowsLoadingThenFormattedMovies() async {
        let sut = makeSUT([1: page(1, ids: [10], of: 1)])

        await loadFirstPage(sut)

        #expect(sut.view.renderedStates == [
            .loading,
            .loaded(MovieListContent(
                movies: [MovieViewModel(id: 10, title: "Movie 10", year: "2020", rating: "★ 7.5",
                                        posterURL: URL(string: "https://image.tmdb.org/t/p/w342/10.jpg"))],
                footer: .none
            ))
        ])
    }

    @Test func firstPageFailureShowsFullScreenError() async {
        let sut = makeSUT([1: .failure(NetworkError.noInternet)])

        await loadFirstPage(sut)

        #expect(sut.view.renderedStates.last == .error(message: NetworkError.noInternet.errorDescription!))
    }

    @Test func noMoviesShowsEmptyState() async {
        let sut = makeSUT([1: page(1, ids: [], of: 0)])

        await loadFirstPage(sut)

        #expect(sut.view.renderedStates.last == .empty(message: "No movies found for this genre."))
    }

    // MARK: Endless scrolling

    @Test func scrollingRepeatedlyLoadsThePageOnce() async {
        let sut = makeSUT([1: page(1, ids: [1], of: 3), 2: page(2, ids: [2], of: 3)])
        await loadFirstPage(sut)

        sut.presenter.didScrollNearEnd()
        sut.presenter.didScrollNearEnd()
        sut.presenter.didScrollNearEnd()
        #expect(sut.view.lastContent?.footer == .loading)
        await sut.presenter.loadTask?.value

        #expect(sut.interactor.requestedPages == [1, 2])
    }

    @Test func lastPageStopsLoading() async {
        let sut = makeSUT([1: page(1, ids: [1], of: 1)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)

        #expect(sut.interactor.requestedPages == [1])
    }

    @Test func moviesRepeatedOnTheNextPageAreSkipped() async {
        let sut = makeSUT([1: page(1, ids: [1, 2], of: 2), 2: page(2, ids: [2, 3], of: 2)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)

        #expect(sut.view.lastContent?.movies.map(\.id) == [1, 2, 3])
    }

    @Test func nextPageFailureKeepsMoviesAndCanBeRetried() async {
        let sut = makeSUT([1: page(1, ids: [1], of: 2), 2: .failure(NetworkError.timeout)])
        await loadFirstPage(sut)

        await scrollNearEnd(sut)
        #expect(sut.view.lastContent?.movies.map(\.id) == [1])
        #expect(sut.view.lastContent?.footer == .error(message: NetworkError.timeout.errorDescription!))

        await scrollNearEnd(sut)      // scrolling must not retry by itself
        #expect(sut.interactor.requestedPages == [1, 2])

        sut.interactor.results[2] = page(2, ids: [2], of: 2)
        sut.presenter.didTapRetryNextPage()
        await sut.presenter.loadTask?.value
        #expect(sut.view.lastContent?.movies.map(\.id) == [1, 2])
    }

    @Test func pullToRefreshStartsAgainFromPageOne() async {
        let sut = makeSUT([1: page(1, ids: [1], of: 2), 2: page(2, ids: [2], of: 2)])
        await loadFirstPage(sut)
        await scrollNearEnd(sut)

        sut.presenter.didPullToRefresh()
        await sut.presenter.loadTask?.value

        #expect(sut.interactor.requestedPages == [1, 2, 1])
        #expect(sut.view.lastContent?.movies.map(\.id) == [1])
    }

    // MARK: Navigation

    @Test func selectingAMovieShowsItsDetail() async {
        let sut = makeSUT([1: page(1, ids: [1, 2], of: 1)])
        await loadFirstPage(sut)

        sut.presenter.didSelectMovie(id: 2)

        #expect(sut.router.shownMovies == [movie(2)])
    }
}

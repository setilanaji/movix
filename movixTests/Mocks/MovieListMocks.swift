//
//  MovieListMock.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation
@testable import movix

final class MockMovieListInteractor: MovieListInteractorProtocol, @unchecked Sendable {
    var results: [Int: Result<Page<Movie>, any Error>]
    private(set) var requestedPages: [Int] = []
    
    init(results: [Int : Result<Page<Movie>, any Error>]) {
        self.results = results
    }
    
    func fetchMovies(genreID: Int, page: Int) async throws -> Page<Movie> {
        requestedPages.append(page)
        guard let result = results[page] else { throw NetworkError.notFound }
        return try result.get()
    }
}

@MainActor
final class MockMovieListView: MovieListViewProtocol {
    
    private(set) var renderedStates: [ViewState<MovieListContent>] = []
    
    var lastContent: MovieListContent? {
        guard case .loaded(let content) = renderedStates.last else { return nil }
        return content
    }
    
    func render(_ state: movix.ViewState<movix.MovieListContent>) {
        renderedStates.append(state)
    }
}

@MainActor
final class MockMovieListRouter: MovieListRouterProtocol {
    private(set) var shownMovies: [Movie] = []

    func showDetail(for movie: Movie) {
        shownMovies.append(movie)
    }
}

@MainActor
final class MockMovieListPresenter: MovieListPresenterProtocol {
    let title = "Action"
    private(set) var viewDidLoadCount = 0

    func viewDidLoad() { viewDidLoadCount += 1 }
    func didPullToRefresh() {}
    func didTapRetry() {}
    func didScrollNearEnd() {}
    func didTapRetryNextPage() {}
    func didSelectMovie(id: Int) {}
}

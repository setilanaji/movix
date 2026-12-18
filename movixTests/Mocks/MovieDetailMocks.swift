//
//  MovieDetailMocks.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//
import Foundation
@testable import movix

final class MockMovieDetailInteractor: MovieDetailInteractorProtocol, @unchecked Sendable {
    var result: Result<MovieDetail, any Error>
    private(set) var requestedIDs: [Int] = []

    init(result: Result<MovieDetail, any Error>) {
        self.result = result
    }

    func fetchDetail(movieID: Int) async throws -> MovieDetail {
        requestedIDs.append(movieID)
        return try result.get()
    }
}

@MainActor
final class MockMovieDetailView: MovieDetailViewProtocol {
    private(set) var renderedStates: [ViewState<MovieDetailViewModel>] = []

    var lastViewModel: MovieDetailViewModel? {
        guard case .loaded(let viewModel) = renderedStates.last else { return nil }
        return viewModel
    }

    func render(_ state: ViewState<MovieDetailViewModel>) {
        renderedStates.append(state)
    }
}

@MainActor
final class MockMovieDetailRouter: MovieDetailRouterProtocol {
    private(set) var openedTrailers: [URL] = []
    private(set) var shownReviews: [(movieID: Int, title: String)] = []

    func openTrailer(_ url: URL) {
        openedTrailers.append(url)
    }

    func showReviews(movieID: Int, title: String) {
        shownReviews.append((movieID, title))
    }
}

@MainActor
final class MockMovieDetailPresenter: MovieDetailPresenterProtocol {
    let title = "Fight Club"
    private(set) var viewDidLoadCount = 0
    private(set) var retryTapCount = 0
    private(set) var trailerTapCount = 0
    private(set) var reviewsTapCount = 0

    func viewDidLoad() { viewDidLoadCount += 1 }
    func didTapRetry() { retryTapCount += 1 }
    func didTapTrailer() { trailerTapCount += 1 }
    func didTapReviews() { reviewsTapCount += 1 }
}

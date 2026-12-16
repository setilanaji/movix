//
//  GenreListContract.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation

// Display data for one row
struct GenreViewModel: Hashable, Sendable {
    let id: Int
    let title: String
}

// Presenter -> View
@MainActor
protocol GenreListViewProtocol: AnyObject {
    func render(_ state: ViewState<[GenreViewModel]>)
}

// View -> Presenter
@MainActor
protocol GenreListPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didPullToRefresh()
    func didTapRetry()
    func didSelectGenre(id: Int)
}

// Presenter -> Interactor
protocol GenreListInteractorProtocol: AnyObject {
    func fetchGenres() async throws -> [Genre]
}

// Presenter -> Router
@MainActor
protocol GenreListRouterProtocol: AnyObject {
    func showMovies(for genres: Genre)
}

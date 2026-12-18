//
//  MovieListContract.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

struct MovieViewModel: Hashable, Sendable {
    let id: Int
    let title: String
    let year: String
    let rating: String
    let posterURL: URL?
}

struct MovieListContent: Equatable, Sendable {
    let movies: [MovieViewModel]
    let footer: ListFooter
}

@MainActor
protocol MovieListViewProtocol: AnyObject {
    func render(_ state: ViewState<MovieListContent>)
}

@MainActor
protocol MovieListPresenterProtocol: AnyObject {
    var title: String { get }
    
    func viewDidLoad()
    func didPullToRefresh()
    func didTapRetry()
    func didScrollNearEnd()
    func didTapRetryNextPage()
    func didSelectMovie(id: Int)
}

protocol MovieListInteractorProtocol: Sendable {
    func fetchMovies(genreID: Int, page: Int) async throws -> Page<Movie>
}

@MainActor
protocol MovieListRouterProtocol: AnyObject {
    func showDetail(for movie: Movie)
}

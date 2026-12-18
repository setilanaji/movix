//
//  MovieListPresenter.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

@MainActor
final class MovieListPresenter: MovieListPresenterProtocol {
    
    weak var view: (any MovieListViewProtocol)?
    var title: String { genre.name }
    
    private let interactor: any MovieListInteractorProtocol
    private let router: any MovieListRouterProtocol
    private let genre: Genre
    
    private var movies: [Movie] = []
    private var nextPage: Int?
    private var footer: ListFooter = .none
    private var isLoading = false
    
    private(set) var loadTask: Task<Void, Never>?
    
    init(genre: Genre, interactor: any MovieListInteractorProtocol, router: any MovieListRouterProtocol) {
        self.interactor = interactor
        self.router = router
        self.genre = genre
    }
        
    func viewDidLoad() {
        loadFirstPage(showSpinner: true)
    }
    
    func didPullToRefresh() {
        loadFirstPage(showSpinner: false)
    }
    
    func didTapRetry() {
        loadFirstPage(showSpinner: true)
    }
    
    func didScrollNearEnd() {
        guard footer == .none else { return }
        loadNextPage()
    }
    
    func didTapRetryNextPage() {
        loadNextPage()
    }
    
    func didSelectMovie(id: Int) {
        guard let movie = movies.first(where: { $0.id == id }) else { return }
        router.showDetail(for: movie)
    }
    
    private func load(page: Int) {
        loadTask?.cancel()
        isLoading = true
        
        loadTask = Task { [weak self, interactor, genre] in
            do {
                let response = try await interactor.fetchMovies(genreID: genre.id, page: page)
                guard !Task.isCancelled else { return }
                self?.show(response)
            } catch {
                guard !Task.isCancelled else { return }
                self?.show(error, page: page)
            }
        }
    }
    
    private func show(_ response: Page<Movie>) {
        isLoading = false
        footer = .none
        nextPage = response.nextPage
        
        if response.page == 1 { movies = [] }
        let knownIDs = Set(movies.map(\.id))
        movies += response.results.filter { !knownIDs.contains($0.id) }
    
        renderMovie()
    }
    
    private func show(_ error: any Error, page: Int) {
        isLoading = false
        let message = (error as? LocalizedError)?.errorDescription ?? NetworkError.unknown.localizedDescription
        
        if page == 1 {
            view?.render(.error(message: message))
        } else {
            footer = .error(message: message)
            renderMovie()
        }
    }
    
    private func renderMovie() {
        if movies.isEmpty {
            view?.render(.empty(message: "No movies found for this genre."))
        } else {
            view?.render(.loaded(MovieListContent(movies: movies.map(makeViewModel), footer: footer)))
        }
    }
    
    private func makeViewModel(_ movie: Movie) -> MovieViewModel {
        let year = String((movie.releaseDate ?? "").prefix(4))
        return MovieViewModel(
            id: movie.id,
            title: movie.title,
            year: year.isEmpty ? "Unknown year" : year,
            rating: String(format: "★ %.1f", movie.voteAverage),
            posterURL: TMDBImage.posterURL(path: movie.posterPath)
        )
    }
    
    private func loadFirstPage(showSpinner: Bool) {
        footer = .none
        if showSpinner { view?.render(.loading)}
        load(page: 1)
    }
    
    private func loadNextPage() {
        guard !isLoading, let nextPage else { return }
        footer = .loading
        renderMovie()
        load(page: nextPage)
    }
}

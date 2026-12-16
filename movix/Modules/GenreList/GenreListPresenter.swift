//
//  GEn.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation

@MainActor
final class GenreListPresenter: GenreListPresenterProtocol {
    
    weak var view: (any GenreListViewProtocol)?
    
    private let interactor: any GenreListInteractorProtocol
    private let router: any GenreListRouterProtocol
    private var genres: [Genre] = []
    
    private(set) var loadTask: Task<Void, Never>?
    
    init(interactor: any GenreListInteractorProtocol, router: any GenreListRouterProtocol, loadTask: Task<Void, Never>? = nil) {
        self.interactor = interactor
        self.router = router
        self.loadTask = loadTask
    }
    
    func viewDidLoad() {
        load(showSpinner: true)
    }
    
    func didPullToRefresh() {
        load(showSpinner: false)
    }
    
    func didTapRetry() {
        load(showSpinner: true)
    }
    
    func didSelectGenre(id: Int) {
        guard let genre = genres.first(where: { $0.id == id} ) else {
            return
        }
        router.showMovies(for: genre)
    }
    
    private func load(showSpinner: Bool) {
        loadTask?.cancel()
        if showSpinner { view?.render(.loading) }
        
        loadTask = Task { [weak self, interactor] in
            do {
                let genres = try await interactor.fetchGenres()
                guard !Task.isCancelled else { return }
                self?.show(genres)
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                self?.show(error)
            }
        }
    }
    
    private func show(_ genres: [Genre]) {
        self.genres = genres
        if genres.isEmpty {
            view?.render(.empty(message: "No genres are available right now."))
        } else {
            view?.render(.loaded(genres.map { GenreViewModel(id: $0.id, title: $0.name)}))
        }
    }
    
    private func show(_ error: any Error) {
        let message = (error as? LocalizedError)?.errorDescription ?? NetworkError.unknown.localizedDescription
        view?.render(.error(message: message))
    }
}

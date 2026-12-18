//
//  MovieDetailPresenter.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

@MainActor
final class MovieDetailPresenter: MovieDetailPresenterProtocol {
    weak var view: (any MovieDetailViewProtocol)?
    var title: String { movie.title }

    private let movie: Movie
    private let interactor: any MovieDetailInteractorProtocol
    private let router: any MovieDetailRouterProtocol
    private var trailerURL: URL?

    private(set) var loadTask: Task<Void, Never>?

    init(movie: Movie, interactor: any MovieDetailInteractorProtocol, router: any MovieDetailRouterProtocol) {
        self.movie = movie
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        load()
    }

    func didTapRetry() {
        load()
    }

    func didTapTrailer() {
        guard let trailerURL else { return }
        router.openTrailer(trailerURL)
    }

    func didTapReviews() {
        router.showReviews(movieID: movie.id, title: movie.title)
    }

    private func load() {
        loadTask?.cancel()
        view?.render(.loading)

        loadTask = Task { [weak self, interactor, movie] in
            do {
                let detail = try await interactor.fetchDetail(movieID: movie.id)
                guard !Task.isCancelled else { return }
                self?.show(detail)
            } catch {
                guard !Task.isCancelled else { return }
                let message = (error as? LocalizedError)?.errorDescription
                    ?? NetworkError.unknown.localizedDescription
                self?.view?.render(.error(message: message))
            }
        }
    }

    private func show(_ detail: MovieDetail) {
        trailerURL = detail.videos.trailer?.youTubeURL
        view?.render(.loaded(makeViewModel(detail)))
    }

    // MARK: Formatting

    private func makeViewModel(_ detail: MovieDetail) -> MovieDetailViewModel {
        let infoParts = [
            year(from: detail.releaseDate),
            runtimeText(minutes: detail.runtime),
            detail.genres.isEmpty ? nil : detail.genres.map(\.name).joined(separator: ", "),
        ]

        return MovieDetailViewModel(
            title: detail.title,
            tagline: nonEmpty(detail.tagline),
            info: infoParts.compactMap { $0 }.joined(separator: " · "),
            rating: ratingText(average: detail.voteAverage, count: detail.voteCount),
            overview: nonEmpty(detail.overview) ?? "No overview available yet.",
            posterURL: TMDBImage.posterURL(path: detail.posterPath),
            backdropURL: TMDBImage.backdropURL(path: detail.backdropPath),
            hasTrailer: trailerURL != nil
        )
    }

    private func nonEmpty(_ text: String?) -> String? {
        guard let text, !text.isEmpty else { return nil }
        return text
    }

    private func year(from releaseDate: String?) -> String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }

    /// 139 → "2h 19m", 120 → "2h", 45 → "45m". Upcoming movies have 0, which means unknown.
    private func runtimeText(minutes: Int?) -> String? {
        guard let minutes, minutes > 0 else { return nil }
        let hours = minutes / 60
        let rest = minutes % 60
        switch (hours, rest) {
        case (0, _): return "\(rest)m"
        case (_, 0): return "\(hours)h"
        default: return "\(hours)h \(rest)m"
        }
    }

    private func ratingText(average: Double, count: Int) -> String {
        guard count > 0 else { return "No ratings yet" }
        let votes = count == 1 ? "1 vote" : "\(count.formatted()) votes"
        return String(format: "★ %.1f · ", average) + votes
    }
}

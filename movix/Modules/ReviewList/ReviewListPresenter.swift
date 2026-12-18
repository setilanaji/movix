//
//  ReviewListPresenter.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

@MainActor
final class ReviewListPresenter: ReviewListPresenterProtocol {
    weak var view: (any ReviewListViewProtocol)?
    let title = "Reviews"

    private let movieID: Int
    private let movieTitle: String
    private let interactor: any ReviewListInteractorProtocol
    private let dateStyle: Date.FormatStyle

    private var reviews: [Review] = []
    private var nextPage: Int?
    private var footer: ListFooter = .none
    private var isLoading = false

    private(set) var loadTask: Task<Void, Never>?

    init(
        movieID: Int,
        movieTitle: String,
        interactor: any ReviewListInteractorProtocol,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) {
        self.movieID = movieID
        self.movieTitle = movieTitle
        self.interactor = interactor
        self.dateStyle = Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale, timeZone: timeZone)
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

    // MARK: Loading

    private func loadFirstPage(showSpinner: Bool) {
        footer = .none
        if showSpinner { view?.render(.loading) }
        load(page: 1)
    }

    private func loadNextPage() {
        guard !isLoading, let nextPage else { return }
        footer = .loading
        renderReviews()
        load(page: nextPage)
    }

    private func load(page: Int) {
        loadTask?.cancel()
        isLoading = true

        loadTask = Task { [weak self, interactor, movieID] in
            do {
                let response = try await interactor.fetchReviews(movieID: movieID, page: page)
                guard !Task.isCancelled else { return }
                self?.show(response)
            } catch {
                guard !Task.isCancelled else { return }
                self?.show(error, page: page)
            }
        }
    }

    private func show(_ response: Page<Review>) {
        isLoading = false
        footer = .none
        nextPage = response.nextPage

        if response.page == 1 { reviews = [] }
        let knownIDs = Set(reviews.map(\.id))
        reviews += response.results.filter { !knownIDs.contains($0.id) }

        renderReviews()
    }

    private func show(_ error: any Error, page: Int) {
        isLoading = false
        let message = (error as? LocalizedError)?.errorDescription
            ?? NetworkError.unknown.localizedDescription

        if page == 1 {
            view?.render(.error(message: message))
        } else {
            footer = .error(message: message)
            renderReviews()
        }
    }

    private func renderReviews() {
        if reviews.isEmpty {
            view?.render(.empty(message: "No reviews for \(movieTitle) yet."))
        } else {
            view?.render(.loaded(ReviewListContent(reviews: reviews.map(makeViewModel), footer: footer)))
        }
    }

    // MARK: Formatting

    private func makeViewModel(_ review: Review) -> ReviewViewModel {
        let author = review.author.trimmingCharacters(in: .whitespacesAndNewlines)
        return ReviewViewModel(
            id: review.id,
            author: author.isEmpty ? "Anonymous" : author,
            rating: review.authorDetails.rating.map { String(format: "★ %g/10", $0) },
            date: dateText(from: review.createdAt),
            content: cleaned(review.content)
        )
    }

    /// "2019-04-23T22:40:39Z" → "Apr 23, 2019" (in the given time zone and locale). Unreadable → nil.
    private func dateText(from isoDate: String) -> String? {
        let date = (try? Date(isoDate, strategy: .iso8601))
            ?? (try? Date(isoDate, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true)))
        return date?.formatted(dateStyle)
    }

    /// Some reviews contain HTML like <em> and Windows line breaks.
    private func cleaned(_ content: String) -> String {
        content
            .replacing("\r\n", with: "\n")
            .replacing(/<[^>]+>/, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

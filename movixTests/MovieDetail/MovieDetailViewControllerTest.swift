//
//  MovieDetailViewControllerTest.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("MovieDetailViewController")
struct MovieDetailViewControllerTests {
    private func makeSUT() -> (sut: MovieDetailViewController, presenter: MockMovieDetailPresenter) {
        let presenter = MockMovieDetailPresenter()
        let sut = MovieDetailViewController(presenter: presenter)
        sut.loadViewIfNeeded()
        return (sut, presenter)
    }

    private func viewModel(tagline: String? = "Mischief. Mayhem. Soap.", hasTrailer: Bool = true) -> MovieDetailViewModel {
        MovieDetailViewModel(
            title: "Fight Club",
            tagline: tagline,
            info: "1999 · 2h 19m · Drama",
            rating: "★ 8.4 · 120 votes",
            overview: "An insomniac office worker meets a soap salesman.",
            posterURL: nil,
            backdropURL: nil,
            hasTrailer: hasTrailer
        )
    }

    @Test func loadsFromXibAndAsksForTheDetail() {
        let (sut, presenter) = makeSUT()

        #expect(sut.title == "Fight Club")
        #expect(presenter.viewDidLoadCount == 1)
    }

    @Test func showsTheMovie() {
        let (sut, _) = makeSUT()

        sut.render(.loading)
        sut.render(.loaded(viewModel()))

        #expect(sut.titleLabel.text == "Fight Club")
        #expect(sut.taglineLabel.text == "Mischief. Mayhem. Soap.")
        #expect(sut.infoLabel.text == "1999 · 2h 19m · Drama")
        #expect(sut.ratingLabel.text == "★ 8.4 · 120 votes")
        #expect(sut.overviewLabel.text == "An insomniac office worker meets a soap salesman.")
        #expect(sut.trailerButton.isHidden == false)
    }

    @Test func hidesWhatTheMovieDoesNotHave() {
        let (sut, _) = makeSUT()

        sut.render(.loaded(viewModel(tagline: nil, hasTrailer: false)))

        #expect(sut.taglineLabel.isHidden)
        #expect(sut.trailerButton.isHidden)
    }

    @Test func buttonsTellThePresenter() {
        let (sut, presenter) = makeSUT()
        sut.render(.loaded(viewModel()))

        sut.trailerButton.sendActions(for: .touchUpInside)
        sut.reviewsButton.sendActions(for: .touchUpInside)

        #expect(presenter.trailerTapCount == 1)
        #expect(presenter.reviewsTapCount == 1)
    }
}

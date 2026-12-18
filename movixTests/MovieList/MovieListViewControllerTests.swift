//
//  MovieListViewControllerTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("MovieListViewController")
struct MovieListViewControllerTests {
    private func movies(_ count: Int) -> [MovieViewModel] {
        (1...count).map { MovieViewModel(id: $0, title: "Movie \($0)", year: "2020", rating: "★ 7.5", posterURL: nil) }
    }

    @Test func loadsFromXibAndDrawsCellsAndFooter() {
        let presenter = MockMovieListPresenter()
        let sut = MovieListViewController(presenter: presenter)
        sut.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)

        sut.loadViewIfNeeded()
        sut.render(.loading)
        sut.render(.loaded(MovieListContent(movies: movies(2), footer: .loading)))
        sut.view.layoutIfNeeded()
        sut.render(.loaded(MovieListContent(movies: movies(2), footer: .error(message: "Offline"))))
        sut.view.layoutIfNeeded()
        sut.render(.error(message: "Offline"))

        #expect(sut.title == "Action")
        #expect(presenter.viewDidLoadCount == 1)
    }
}

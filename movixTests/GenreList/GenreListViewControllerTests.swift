//
//  GenreListViewControllerTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("GenreListViewController")
struct GenreListViewControllerTests {
    @Test func loadsfromXIBAndRenderStates() {
        let presenter = MockGenreListPresenter()
        let sut = GenreListViewController(presenter: presenter)
        
        sut.loadViewIfNeeded()
        sut.render(.loading)
        sut.render(.loaded([GenreViewModel(id: 34, title: "Action")]))
        sut.render(.error(message: "Offline"))
        
        #expect(presenter.viewDidLoadCount == 1)
    }
}

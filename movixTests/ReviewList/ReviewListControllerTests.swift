//
//  ReviewListControllerTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("ReviewListViewController")
struct ReviewListViewControllerTests {
    private func reviews(_ count: Int) -> [ReviewViewModel] {
        (1...count).map {
            ReviewViewModel(id: "r\($0)", author: "Reader \($0)", rating: "★ 8/10", date: "Apr 23, 2019", content: "Review \($0)")
        }
    }

    @Test func loadsFromXibAndDrawsCellsAndFooter() {
        let presenter = MockReviewListPresenter()
        let sut = ReviewListViewController(presenter: presenter)
        sut.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)

        sut.loadViewIfNeeded()
        sut.render(.loading)
        sut.render(.loaded(ReviewListContent(reviews: reviews(2), footer: .loading)))
        sut.view.layoutIfNeeded()
        sut.render(.loaded(ReviewListContent(reviews: reviews(2), footer: .error(message: "Offline"))))
        sut.view.layoutIfNeeded()
        sut.render(.empty(message: "No reviews for Fight Club yet."))
        sut.render(.error(message: "Offline"))

        #expect(sut.title == "Reviews")
        #expect(presenter.viewDidLoadCount == 1)
    }
}

//
//  ReviewCellTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Testing
import UIKit
@testable import movix

@MainActor
@Suite("ReviewCell")
struct ReviewCellTests {
    private func makeCell() throws -> ReviewCell {
        let objects = UINib(nibName: "ReviewCell", bundle: nil).instantiate(withOwner: nil)
        return try #require(objects.first as? ReviewCell)
    }

    @Test func showsTheReview() throws {
        let cell = try makeCell()

        cell.configure(with: ReviewViewModel(id: "r1", author: "Gimly", rating: "★ 9/10", date: "Apr 23, 2019", content: "Great film."), isExpanded: false)

        #expect(cell.authorLabel.text == "Gimly")
        #expect(cell.ratingLabel.text == "★ 9/10")
        #expect(cell.dateLabel.text == "Apr 23, 2019")
        #expect(cell.contentLabel.text == "Great film.")
        #expect(cell.ratingLabel.isHidden == false)
        #expect(cell.dateLabel.isHidden == false)
    }

    @Test func hidesMissingRatingAndDate() throws {
        let cell = try makeCell()

        cell.configure(with: ReviewViewModel(id: "r1", author: "Gimly", rating: nil, date: nil, content: "Great film."), isExpanded: false)

        #expect(cell.ratingLabel.isHidden)
        #expect(cell.dateLabel.isHidden)
    }

    @Test func longReviewIsCollapsedUntilExpanded() throws {
        let cell = try makeCell()
        let review = ReviewViewModel(id: "r1", author: "Gimly", rating: nil, date: nil, content: "Long review.")

        cell.configure(with: review, isExpanded: false)
        #expect(cell.contentLabel.numberOfLines == 8)

        cell.configure(with: review, isExpanded: true)
        #expect(cell.contentLabel.numberOfLines == 0)
    }
}

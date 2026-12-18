//
//  ReviewTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("Review")
struct ReviewTests {
    private func decode(_ json: String) throws -> Page<Review> {
        try JSONDecoder.tmdb.decode(Page<Review>.self, from: Data(json.utf8))
    }

    @Test func decodesAPageOfReviews() throws {
        let page = try decode("""
        {
          "id": 550, "page": 1, "total_pages": 4, "total_results": 61,
          "results": [{
            "id": "5cbf9b8e0e0a2671d03b1e74",
            "author": "Gimly",
            "author_details": { "name": "", "username": "Gimly", "avatar_path": "/x.jpg", "rating": 9.0 },
            "content": "Great film.",
            "created_at": "2019-04-24T15:24:16Z",
            "updated_at": "2021-06-23T15:58:19Z",
            "url": "https://www.themoviedb.org/review/5cbf9b8e0e0a2671d03b1e74"
          }]
        }
        """)

        #expect(page.nextPage == 2)
        #expect(page.results == [Review(
            id: "5cbf9b8e0e0a2671d03b1e74",
            author: "Gimly",
            authorDetails: Review.AuthorDetails(rating: 9),
            content: "Great film.",
            createdAt: "2019-04-24T15:24:16Z"
        )])
    }

    @Test func reviewWithoutRatingStillDecodes() throws {
        let page = try decode("""
        {
          "page": 1, "total_pages": 1,
          "results": [{
            "id": "abc", "author": "garethmb",
            "author_details": { "name": "", "username": "garethmb", "avatar_path": null, "rating": null },
            "content": "Hmm.", "created_at": "2019-04-23T22:40:39Z"
          }]
        }
        """)

        let review = try #require(page.results.first)
        #expect(review.authorDetails.rating == nil)
    }

    @Test func movieWithoutReviewsHasNoNextPage() throws {
        let page = try decode(#"{ "id": 1653298, "page": 1, "total_pages": 0, "total_results": 0, "results": [] }"#)

        #expect(page.results.isEmpty)
        #expect(page.nextPage == nil)
    }
}

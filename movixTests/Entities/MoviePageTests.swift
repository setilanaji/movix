//
//  MoviePageTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation
import Testing
@testable import movix

struct MoviePageTests {
    private func decode(_ json: String) throws -> Page<Movie> {
        try JSONDecoder.tmdb.decode(Page<Movie>.self, from: Data(json.utf8))
    }
    
    @Test func decodeAPageOfMovies() throws {
        let page = try decode("""
                {
                  "page": 1,
                  "total_pages": 11,
                  "results": [{
                    "id": 123, "title": "Fight Club", "overview": "Soap.",
                    "poster_path": "/abc.jpg", "release_date": "1999-10-15", "vote_average": 8.4
                  }]
                }
                """)
        
        #expect(page.totalPages == 11)
        #expect(page.page == 1)
        #expect(page.results == [
            Movie(
                id: 123,
                title: "Fight Club",
                overview: "Soap.",
                posterPath: "/abc.jpg",
                releaseDate: "1999-10-15",
                voteAverage: 8.4
            )
        ])
    }
    
    @Test func missingPosterAndImageStillDecode() throws {
        let page = try decode("""
                {
                  "page": 1, "total_pages": 1,
                  "results": [{ "id": 1, "title": "Untitled", "overview": "", "poster_path": null, "vote_average": 0 }]
                }
                """)
        
        let movie = try #require(page.results.first)
        #expect(movie.posterPath == nil)
        #expect(movie.releaseDate == nil)
    }
    
    @Test(arguments: [
        (1, 3, 2),
        (3, 3, nil),
        (1, 0, nil),
        (500, 800, nil)
    ])
    func nextPage(page: Int, totalPages: Int, expected: Int?) {
        let sut = Page<Movie>(page: page, results: [], totalPages: totalPages)
        #expect(sut.nextPage == expected)
    }
    
    @Test func posterURLAddsHostAndSize() {
        #expect(TMDBImage.posterURL(path: "/abc.jpg")?.absoluteString == "https://image.tmdb.org/t/p/w342/abc.jpg")
        #expect(TMDBImage.posterURL(path: nil) == nil)
    }
}

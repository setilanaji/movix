//
//  MovieDetailTests.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation
import Testing
@testable import movix

@Suite("MovieDetail")
struct MovieDetailTests {
    private func decode(_ json: String) throws -> MovieDetail {
        try JSONDecoder.tmdb.decode(MovieDetail.self, from: Data(json.utf8))
    }

    @Test func decodesDetailWithGenresAndVideos() throws {
        let detail = try decode("""
            {
              "id": 550, "title": "Fight Club", "overview": "Soap.",
              "tagline": "Mischief. Mayhem. Soap.", "release_date": "1999-10-15", "runtime": 139,
              "vote_average": 8.4, "vote_count": 30000,
              "genres": [{ "id": 18, "name": "Drama" }],
              "poster_path": "/poster.jpg", "backdrop_path": "/backdrop.jpg",
              "videos": { "results": [
                { "key": "abc", "name": "Official Trailer", "site": "YouTube", "type": "Trailer", "official": true }
              ] }
            }
            """)

        #expect(detail.title == "Fight Club")
        #expect(detail.runtime == 139)
        #expect(detail.voteCount == 30000)
        #expect(detail.genres == [Genre(id: 18, name: "Drama")])
        #expect(detail.backdropPath == "/backdrop.jpg")
        #expect(detail.videos.trailer?.key == "abc")
    }

    @Test func upcomingMovieWithMissingInfoStillDecodes() throws {
        // Shape of a real upcoming movie: no tagline, runtime 0, no images, no videos.
        let detail = try decode("""
            {
              "id": 1, "title": "Untitled", "overview": "", "tagline": "", "release_date": "",
              "runtime": 0, "vote_average": 0, "vote_count": 0, "genres": [],
              "poster_path": null, "backdrop_path": null,
              "videos": { "results": [] }
            }
            """)

        #expect(detail.posterPath == nil)
        #expect(detail.backdropPath == nil)
        #expect(detail.videos.trailer == nil)
    }

    @Test func backdropURLUsesTheWiderSize() {
        #expect(TMDBImage.backdropURL(path: "/b.jpg")?.absoluteString == "https://image.tmdb.org/t/p/w780/b.jpg")
        #expect(TMDBImage.backdropURL(path: nil) == nil)
    }
}

@Suite("Trailer choice")
struct TrailerChoiceTests {
    private func video(_ key: String, type: String, site: String = "YouTube", official: Bool = true) -> Video {
        Video(key: key, name: key, site: site, type: type, official: official)
    }

    @Test func prefersTheOfficialTrailer() {
        let videos = VideoList(results: [
            video("clip", type: "Clip"),
            video("fan", type: "Trailer", official: false),
            video("official", type: "Trailer"),
        ])
        #expect(videos.trailer?.key == "official")
    }

    @Test func usesAnUnofficialTrailerWhenThereIsNoOfficialOne() {
        let videos = VideoList(results: [video("teaser", type: "Teaser"), video("fan", type: "Trailer", official: false)])
        #expect(videos.trailer?.key == "fan")
    }

    @Test func fallsBackToATeaser() {
        let videos = VideoList(results: [video("feature", type: "Featurette"), video("teaser", type: "Teaser")])
        #expect(videos.trailer?.key == "teaser")
    }

    @Test(arguments: [
        [Video](),
        [Video(key: "f", name: "f", site: "YouTube", type: "Featurette", official: true)],
        [Video(key: "v", name: "v", site: "Vimeo", type: "Trailer", official: true)],
    ])
    func noSuitableVideoMeansNoTrailer(results: [Video]) {
        #expect(VideoList(results: results).trailer == nil)
    }

    @Test func youTubeURLUsesTheKey() {
        #expect(video("dfeUzm6KF4g", type: "Trailer").youTubeURL?.absoluteString == "https://www.youtube.com/watch?v=dfeUzm6KF4g")
        #expect(video("x", type: "Trailer", site: "Vimeo").youTubeURL == nil)
    }
}

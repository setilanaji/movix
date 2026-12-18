//
//  EndpointTest.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
import Testing
@testable import movix

struct EndpointTest {
    private let baseURL = URL(string: "https://api.themoviedb.org")!
    
    @Test func genresURL() {
        #expect(
            Endpoint.genres.url(baseURL: baseURL)?.absoluteString == "https://api.themoviedb.org/3/genre/movie/list?language=en-US"
        )
    }
    
    @Test func discoverMoviesIncludesGenreAndPage() throws {
        let url = try #require(Endpoint.discoverMovies(genreID: 20, page: 1).url(baseURL: baseURL))
        let items = URLComponents(
            url: url,
            resolvingAgainstBaseURL: false
        )?.queryItems ?? []
        
        #expect(url.path == "/3/discover/movie")
        #expect(items.contains(URLQueryItem(name: "with_genres", value: "20")))
        #expect(items.contains(URLQueryItem(name: "page", value: "1")))
    }
    
    @Test func movieScopedEndpointsUseTheMovieID() {
        #expect(
            Endpoint.reviews(movieID: 1, page: 2).url(baseURL: baseURL)?.absoluteString == "https://api.themoviedb.org/3/movie/1/reviews?page=2"
        )
        #expect(
            Endpoint.videos(movieID: 3).url(baseURL: baseURL)?.absoluteString == "https://api.themoviedb.org/3/movie/3/videos"
        )
    }
    
    @Test func movieDetailAlsoAsksForVideos() {
        #expect(
            Endpoint.movieDetail(id: 550).url(baseURL: baseURL)?.absoluteString
                == "https://api.themoviedb.org/3/movie/550?append_to_response=videos"
        )
    }
}

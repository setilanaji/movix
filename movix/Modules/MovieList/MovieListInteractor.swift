//
//  MovieLilstInteractor.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

final class MovieListInteractor: MovieListInteractorProtocol {
    private let apiClient: any APIClientProtocol
    
    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func fetchMovies(genreID: Int, page: Int) async throws -> Page<Movie> {
        try await apiClient.request(.discoverMovies(genreID: genreID, page: page), as: Page<Movie>.self)
    }
}

//
//  GenreListInteractor.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation

final class GenreListInteractor: GenreListInteractorProtocol {
    
    private let apiClient: any APIClientProtocol
    
    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func fetchGenres() async throws -> [Genre] {
        let response = try await apiClient.request(.genres, as: GenreListResponse.self)
        return response.genres.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }
    
    
}

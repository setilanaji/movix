//
//  MovieDetailInteractor.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

final class MovieDetailInteractor: MovieDetailInteractorProtocol {
    private let apiClient: any APIClientProtocol

    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchDetail(movieID: Int) async throws -> MovieDetail {
        try await apiClient.request(.movieDetail(id: movieID), as: MovieDetail.self)
    }
}

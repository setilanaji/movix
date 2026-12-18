//
//  ReviewListInteractor.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

final class ReviewListInteractor: ReviewListInteractorProtocol {
    private let apiClient: any APIClientProtocol

    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchReviews(movieID: Int, page: Int) async throws -> Page<Review> {
        try await apiClient.request(.reviews(movieID: movieID, page: page), as: Page<Review>.self)
    }
}

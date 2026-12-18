//
//  MovieListRouter.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

@MainActor
final class MovieListRouter: MovieListRouterProtocol {
    weak var viewController: UIViewController?

    private let apiClient: any APIClientProtocol

    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }

    func showDetail(for movie: Movie) {
        let detail = MovieDetailBuilder.build(movie: movie, apiClient: apiClient)
        viewController?.navigationController?.pushViewController(detail, animated: true)
    }
}

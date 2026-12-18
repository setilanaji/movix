//
//  MovieDetailBuilder.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

@MainActor
enum MovieDetailBuilder {
    static func build(movie: Movie, apiClient: any APIClientProtocol) -> UIViewController {
        let interactor = MovieDetailInteractor(apiClient: apiClient)
        let router = MovieDetailRouter(apiClient: apiClient)
        let presenter = MovieDetailPresenter(movie: movie, interactor: interactor, router: router)
        let view = MovieDetailViewController(presenter: presenter)

        presenter.view = view
        router.viewController = view

        return view
    }
}

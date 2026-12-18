//
//  MovieListBuilder.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

@MainActor
enum MovieListBuilder {
    static func build(genre: Genre, apiClient: any APIClientProtocol) -> UIViewController {
        let interactor = MovieListInteractor(apiClient: apiClient)
        let router = MovieListRouter(apiClient: apiClient)
        let presenter = MovieListPresenter(genre: genre, interactor: interactor, router: router)
        let view = MovieListViewController(presenter: presenter)
        
        presenter.view = view
        router.viewController = view
        
        return view
    }
}


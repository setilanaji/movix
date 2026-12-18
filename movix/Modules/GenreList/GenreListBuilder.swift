//
//  GenreListBuilder.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

@MainActor
enum GenreListBuilder {
    static func build(apiClient: any APIClientProtocol) -> UIViewController {
        let interactor = GenreListInteractor(apiClient: apiClient)
        let router = GenreListRouter(apiClient: apiClient)
        let presenter = GenreListPresenter(interactor: interactor, router: router)
        let view = GenreListViewController(presenter: presenter)
        
        presenter.view = view
        router.viewController = view
        return view
    }
}

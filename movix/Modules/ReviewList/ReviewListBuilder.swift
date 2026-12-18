//
//  ReviewListBuilder.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

@MainActor
enum ReviewListBuilder {
    static func build(movieID: Int, movieTitle: String, apiClient: any APIClientProtocol) -> UIViewController {
        let interactor = ReviewListInteractor(apiClient: apiClient)
        let presenter = ReviewListPresenter(movieID: movieID, movieTitle: movieTitle, interactor: interactor)
        let view = ReviewListViewController(presenter: presenter)

        presenter.view = view

        return view
    }
}

//
//  MovieDetailRouter.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

@MainActor
final class MovieDetailRouter: MovieDetailRouterProtocol {
    weak var viewController: UIViewController?

    private let apiClient: any APIClientProtocol
    private let openURL: @MainActor (URL) -> Void

    init(
        apiClient: any APIClientProtocol,
        openURL: @escaping @MainActor (URL) -> Void = { UIApplication.shared.open($0)
        }
    ) {
        self.apiClient = apiClient
        self.openURL = openURL
    }

    func openTrailer(_ url: URL) {
        openURL(url)
    }

    func showReviews(movieID: Int, title: String) {
        let reviews = ReviewListBuilder.build(movieID: movieID, movieTitle: title, apiClient: apiClient)
        viewController?.navigationController?.pushViewController(reviews, animated: true)
    }
}

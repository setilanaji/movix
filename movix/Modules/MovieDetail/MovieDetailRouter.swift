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

    private let openURL: @MainActor (URL) -> Void

    init(openURL: @escaping @MainActor (URL) -> Void = { UIApplication.shared.open($0) }) {
        self.openURL = openURL
    }

    func openTrailer(_ url: URL) {
        openURL(url)
    }

    func showReviews(movieID: Int, title: String) {
        let placeholder = UIViewController()
        placeholder.title = "Reviews"
        placeholder.view.backgroundColor = .systemBackground
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}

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

    func showDetail(for movie: Movie) {
        let placeholder = UIViewController()
        placeholder.title = movie.title
        placeholder.view.backgroundColor = .systemBackground
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}

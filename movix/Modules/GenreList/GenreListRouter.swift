//
//  GenreListRouter.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

@MainActor
final class GenreListRouter: GenreListRouterProtocol {
    weak var viewController: UIViewController?
    
    func showMovies(for genre: Genre) {
        let placeholder = UIViewController()
        placeholder.title = genre.name
        placeholder.view.backgroundColor = .systemBackground
        
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}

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
    
    private let apiClient: any APIClientProtocol
    
    init(apiClient: any APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func showMovies(for genre: Genre) {
        let movieList = MovieListBuilder.build(genre: genre, apiClient: apiClient)
        viewController?.navigationController?.pushViewController(movieList, animated: true)
    }
}

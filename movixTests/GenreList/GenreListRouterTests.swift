//
//  GenreListRouterTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit
import Testing
@testable import movix

@MainActor
@Suite("GenreListRouter")
struct GenreListRouterTests {
    
    @Test func `showMoviesPushesAScreenTitleWithTheGenre`() {
        let root = UIViewController()
        let navigationController = UINavigationController(rootViewController: root)
        let router = GenreListRouter(
            apiClient: StubAPIClient(response: .success(Page<Movie>(page: 1, results: [], totalPages: 0)))
        )
        router.viewController = root
        
        router.showMovies(for: Genre(id: 29, name: "Action"))
        
        #expect(navigationController.viewControllers.count == 2)
        #expect(navigationController.topViewController?.title == "Action")
        #expect(navigationController.topViewController is MovieListViewController)
    }
}

//
//  SceneDelegate.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        let navigationController = UINavigationController(rootViewController: makeGenreList())
        navigationController.navigationBar.prefersLargeTitles = true
        
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        self.window = window
    }
    
    private func makeGenreList() -> UIViewController {
        let interactor = GenreListInteractor(apiClient: APIClient(accessToken: AppConfig.tmdbAccessToken))
        let presenter = GenreListPresenter(interactor: interactor, router: TemporaryRouter())
        let view = GenreListViewController(presenter: presenter)
        presenter.view = view
        return view
    }
    
    private final class TemporaryRouter: GenreListRouterProtocol {
        func showMovies(for genre: Genre) {
            print("selected", genre.name)
        }
    }
}


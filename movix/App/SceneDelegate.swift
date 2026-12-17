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
        
        let apiClient = APIClient(accessToken: AppConfig.tmdbAccessToken)
        
        let navigationController = UINavigationController(
            rootViewController: GenreListBuilder.build(apiClient: apiClient)
        )
        navigationController.navigationBar.prefersLargeTitles = true
        
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        self.window = window
    }
}


//
//  ViewController.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground
        title = "Genres"
        
        Task {
            let client = APIClient(accessToken: AppConfig.tmdbAccessToken)
            do {
                let response = try await client.request(.genres, as: GenreListResponse.self)
                print("✅ \(response.genres.count) genres:", response.genres.map(\.name))
            } catch {
                print("❌", error.localizedDescription)
            }
        }
    }


}


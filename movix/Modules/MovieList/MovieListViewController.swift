//
//  MovieListViewController.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

class MovieListViewController: UIViewController {
    
    private let presenter: any MovieListPresenterProtocol
    
    
    init(presenter: any MovieListPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: "MovieListViewController", bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

    }

}

extension MovieListViewController: MovieListViewProtocol {
    func render(_ state: ViewState<MovieListContent>) {
        
    }
    
    
}

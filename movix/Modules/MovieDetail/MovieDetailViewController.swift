//
//  MovieDetailViewController.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

final class MovieDetailViewController: UIViewController {
    @IBOutlet private weak var scrollView: UIScrollView!
    @IBOutlet private weak var backdropImageView: UIImageView!
    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private(set) weak var titleLabel: UILabel!
    @IBOutlet private(set) weak var taglineLabel: UILabel!
    @IBOutlet private(set) weak var infoLabel: UILabel!
    @IBOutlet private(set) weak var ratingLabel: UILabel!
    @IBOutlet private(set) weak var overviewLabel: UILabel!
    @IBOutlet private(set) weak var trailerButton: UIButton!
    @IBOutlet private(set) weak var reviewsButton: UIButton!
    @IBOutlet private weak var stateView: StateView!

    private let presenter: any MovieDetailPresenterProtocol
    private var imageTasks: [Task<Void, Never>] = []

    init(presenter: any MovieDetailPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: "MovieDetailViewController", bundle: nil)
        title = presenter.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        stateView.onTapRetry = { [weak self] in self?.presenter.didTapRetry() }
        presenter.viewDidLoad()
    }

    @IBAction private func trailerTapped() {
        presenter.didTapTrailer()
    }

    @IBAction private func reviewsTapped() {
        presenter.didTapReviews()
    }

    private func show(_ movie: MovieDetailViewModel) {
        titleLabel.text = movie.title
        taglineLabel.text = movie.tagline
        taglineLabel.isHidden = movie.tagline == nil
        infoLabel.text = movie.info
        infoLabel.isHidden = movie.info.isEmpty
        ratingLabel.text = movie.rating
        overviewLabel.text = movie.overview
        trailerButton.isHidden = !movie.hasTrailer
        backdropImageView.isHidden = movie.backdropURL == nil
        posterImageView.layer.cornerRadius = 8

        imageTasks.forEach { $0.cancel() }
        imageTasks = [
            loadImage(from: movie.backdropURL, into: backdropImageView),
            loadImage(from: movie.posterURL, into: posterImageView),
        ].compactMap { $0 }
    }

    private func loadImage(from url: URL?, into imageView: UIImageView) -> Task<Void, Never>? {
        imageView.image = nil
        guard let url else { return nil }

        return Task { [weak imageView] in
            let image = await ImageLoader.shared.image(for: url)
            guard !Task.isCancelled else { return }
            imageView?.image = image
        }
    }
}

extension MovieDetailViewController: MovieDetailViewProtocol {
    func render(_ state: ViewState<MovieDetailViewModel>) {
        switch state {
        case .loading:
            scrollView.isHidden = true
            stateView.showLoading()
        case .loaded(let movie):
            show(movie)
            scrollView.isHidden = false
            stateView.hide()
        case .empty(let message), .error(let message):
            scrollView.isHidden = true
            stateView.showMessage(message, retryable: true)
        }
    }
}

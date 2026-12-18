//
//  MovieListViewController.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

class MovieListViewController: UIViewController {
    private enum Section { case movies, footer }
    
    private enum Item: Hashable {
        case movie(MovieViewModel)
        case footer(ListFooter)
    }
    
    private let prefetchDistance = 5
    
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var stateView: StateView!
    
    private let presenter: any MovieListPresenterProtocol
    private let refreshControl = UIRefreshControl()
    private lazy var dataSource = makeDataSource()
    
    
    init(presenter: any MovieListPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: "MovieListViewController", bundle: nil)
        title = presenter.title
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        setupCollectionView()
        stateView.onTapRetry = { [weak self] in self?.presenter.didTapRetry() }
        presenter.viewDidLoad()
    }
    
    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, Item> {
        let movieRegistration = UICollectionView.CellRegistration<MovieCell, MovieViewModel>(cellNib: UINib(nibName: "MovieCell", bundle: nil)) { cell, _, movie in
            cell.configure(with: movie)
        }
        
        let footerRegistration = UICollectionView.CellRegistration<FooterCell, ListFooter>(
                    cellNib: UINib(nibName: "FooterCell", bundle: nil)
        ) { [weak self] cell, _, footer in
            cell.configure(with: footer)
            cell.onRetry = { self?.presenter.didTapRetryNextPage() }
        }
        
        return UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, item in
            switch item {
            case .movie(let movie):
                collectionView.dequeueConfiguredReusableCell(using: movieRegistration, for: indexPath, item: movie)
            case .footer(let footer):
                collectionView.dequeueConfiguredReusableCell(using: footerRegistration, for: indexPath, item: footer)
            }
        }
    }

    private func setupCollectionView() {
        var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        configuration.showsSeparators = false
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
        collectionView.refreshControl = refreshControl
        
        refreshControl.addAction(
            UIAction { [weak self] _ in self?.presenter.didPullToRefresh() },
            for: .valueChanged
        )
    }
    
    
}

extension MovieListViewController: MovieListViewProtocol {
    func render(_ state: ViewState<MovieListContent>) {
        if case .loading = state {} else { refreshControl.endRefreshing() }
        
        switch state {
        case .loading:
            stateView.showLoading()
        case .loaded(let content):
            var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
            snapshot.appendSections([.movies])
            snapshot.appendItems(content.movies.map(Item.movie), toSection: .movies)

            if content.footer != .none {
                snapshot.appendSections([.footer])
                snapshot.appendItems([.footer(content.footer)], toSection: .footer)
            }
            
            dataSource.apply(snapshot, animatingDifferences: false)
            stateView.hide()
        case .empty(let message), .error(let message):
            stateView.showMessage(message, retryable: true)
        }
    }
}

extension MovieListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
        let movieCount = dataSource.snapshot().numberOfItems(inSection: .movies)
        guard case .movie = dataSource.itemIdentifier(for: indexPath) else { return }
        
        if indexPath.item >= movieCount - prefetchDistance {
            presenter.didScrollNearEnd()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard case .movie(let movie) = dataSource.itemIdentifier(for: indexPath) else { return }
        presenter.didSelectMovie(id: movie.id)
    }
}

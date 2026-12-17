//
//  GenreListViewController.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

class GenreListViewController: UIViewController {
    
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var stateView: StateView!
    
    private let presenter: any GenreListPresenterProtocol
    private let refreshControl = UIRefreshControl()
    private lazy var dataSource = makeDataSource()
    
    private enum Section { case main }
    
    init(presenter: any GenreListPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: "GenreListViewController", bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "Genres"
        
        setupCollectionView()
        stateView.onTapRetry = { [weak self] in self?.presenter.didTapRetry() }
        
        presenter.viewDidLoad()
    }
    
    private func setupCollectionView() {
        let configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
        collectionView.refreshControl = refreshControl
        collectionView.delegate = self
        
        refreshControl.addAction(
            UIAction { [weak self] _ in
                self?.presenter.didPullToRefresh()
            },
            for: .valueChanged)
    }
    
    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, GenreViewModel> {
        let registration = UICollectionView.CellRegistration<UICollectionViewListCell, GenreViewModel> { cell, index, genre in
            
            var content = cell.defaultContentConfiguration()
            content.text = genre.title
            cell.contentConfiguration = content
            cell.accessories = [.disclosureIndicator()]
        }
        
        return UICollectionViewDiffableDataSource(
            collectionView: collectionView) { collectionView, indexPath, genre in
                collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: genre)
            }
    }
}

extension GenreListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let genre = dataSource.itemIdentifier(for: indexPath) else { return }
        presenter.didSelectGenre(id: genre.id)
    }
}

extension GenreListViewController: GenreListViewProtocol {
    func render(_ state: ViewState<[GenreViewModel]>) {
        if case .loading = state {} else { refreshControl.endRefreshing() }
        
        switch state {
        case .loading:
            stateView.showLoading()
        case .loaded(let genres):
            var snapshot = NSDiffableDataSourceSnapshot<Section, GenreViewModel>()
            snapshot.appendSections([.main])
            snapshot.appendItems(genres)
            dataSource.apply(snapshot, animatingDifferences: false)
            stateView.hide()
        case .empty(let message), .error(let message):
            stateView.showMessage(message, retryable: true)
        }
    }
}

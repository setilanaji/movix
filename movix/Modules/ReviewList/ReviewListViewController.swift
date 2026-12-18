//
//  ReviewListViewController.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

final class ReviewListViewController: UIViewController {
    
    private enum Section { case reviews, footer }

    private enum Item: Hashable {
        case review(ReviewViewModel)
        case footer(ListFooter)
    }

    /// Reviews are tall, so start the next page a little closer to the end than for movies.
    private let prefetchDistance = 3

    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var stateView: StateView!

    private let presenter: any ReviewListPresenterProtocol
    private let refreshControl = UIRefreshControl()
    private lazy var dataSource = makeDataSource()

    private var expandedReviewIDs: Set<String> = []

    init(presenter: any ReviewListPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: "ReviewListViewController", bundle: nil)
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

    private func setupCollectionView() {
        let configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
        collectionView.refreshControl = refreshControl

        refreshControl.addAction(
            UIAction { [weak self] _ in self?.presenter.didPullToRefresh() },
            for: .valueChanged
        )
    }

    private func makeDataSource() -> UICollectionViewDiffableDataSource<Section, Item> {
        let reviewRegistration = UICollectionView.CellRegistration<ReviewCell, ReviewViewModel>(
            cellNib: UINib(nibName: "ReviewCell", bundle: nil)
        ) { [weak self] cell, _, review in
            cell.configure(with: review, isExpanded: self?.expandedReviewIDs.contains(review.id) ?? false)
        }

        let footerRegistration = UICollectionView.CellRegistration<FooterCell, ListFooter>(
            cellNib: UINib(nibName: "FooterCell", bundle: nil)
        ) { [weak self] cell, _, footer in
            cell.configure(with: footer)
            cell.onRetry = { self?.presenter.didTapRetryNextPage() }
        }

        return UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, item in
            switch item {
            case .review(let review):
                collectionView.dequeueConfiguredReusableCell(using: reviewRegistration, for: indexPath, item: review)
            case .footer(let footer):
                collectionView.dequeueConfiguredReusableCell(using: footerRegistration, for: indexPath, item: footer)
            }
        }
    }
}

extension ReviewListViewController: ReviewListViewProtocol {
    func render(_ state: ViewState<ReviewListContent>) {
        if case .loading = state {} else { refreshControl.endRefreshing() }

        switch state {
        case .loading:
            stateView.showLoading()
        case .loaded(let content):
            var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
            snapshot.appendSections([.reviews])
            snapshot.appendItems(content.reviews.map(Item.review), toSection: .reviews)

            if content.footer != .none {
                snapshot.appendSections([.footer])
                snapshot.appendItems([.footer(content.footer)], toSection: .footer)
            }

            dataSource.apply(snapshot, animatingDifferences: false)
            stateView.hide()
        case .empty(let message):
            stateView.showMessage(message, retryable: false)
        case .error(let message):
            stateView.showMessage(message, retryable: true)
        }
    }
}

extension ReviewListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        guard case .review = dataSource.itemIdentifier(for: indexPath) else { return }

        let reviewCount = dataSource.snapshot().numberOfItems(inSection: .reviews)
        if indexPath.item >= reviewCount - prefetchDistance {
            presenter.didScrollNearEnd()
        }
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard case .review(let review) = dataSource.itemIdentifier(for: indexPath) else { return }

        if expandedReviewIDs.contains(review.id) {
            expandedReviewIDs.remove(review.id)
        } else {
            expandedReviewIDs.insert(review.id)
        }

        var snapshot = dataSource.snapshot()
        snapshot.reconfigureItems([.review(review)])
        dataSource.apply(snapshot, animatingDifferences: true)
    }
}

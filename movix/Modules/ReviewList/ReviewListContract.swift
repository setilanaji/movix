//
//  ReviewListContract.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

struct ReviewViewModel: Hashable, Sendable {
    let id: String
    let author: String
    let rating: String?
    let date: String?
    let content: String
}

struct ReviewListContent: Equatable, Sendable {
    let reviews: [ReviewViewModel]
    let footer: ListFooter
}

@MainActor
protocol ReviewListViewProtocol: AnyObject {
    func render(_ state: ViewState<ReviewListContent>)
}

@MainActor
protocol ReviewListPresenterProtocol: AnyObject {
    var title: String { get }

    func viewDidLoad()
    func didPullToRefresh()
    func didTapRetry()
    func didScrollNearEnd()
    func didTapRetryNextPage()
}

protocol ReviewListInteractorProtocol: Sendable {
    func fetchReviews(movieID: Int, page: Int) async throws -> Page<Review>
}

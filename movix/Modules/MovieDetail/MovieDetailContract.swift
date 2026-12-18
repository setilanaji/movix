//
//  MovieDetailContract.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

struct MovieDetailViewModel: Equatable, Sendable {
    let title: String
    let tagline: String?
    let info: String
    let rating: String
    let overview: String
    let posterURL: URL?
    let backdropURL: URL?
    let hasTrailer: Bool
}

@MainActor
protocol MovieDetailViewProtocol: AnyObject {
    func render(_ state: ViewState<MovieDetailViewModel>)
}

@MainActor
protocol MovieDetailPresenterProtocol: AnyObject {
    var title: String { get }

    func viewDidLoad()
    func didTapRetry()
    func didTapTrailer()
    func didTapReviews()
}

protocol MovieDetailInteractorProtocol: Sendable {
    func fetchDetail(movieID: Int) async throws -> MovieDetail
}

@MainActor
protocol MovieDetailRouterProtocol: AnyObject {
    func openTrailer(_ url: URL)
    func showReviews(movieID: Int, title: String)
}

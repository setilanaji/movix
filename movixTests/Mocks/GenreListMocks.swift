//
//  GenreListMocks.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
import Testing
@testable import movix

final class MockGenreListInteractor: GenreListInteractorProtocol,
                                     @unchecked Sendable {
    var result: Result<[Genre], any Error>
    private(set) var fetchCount = 0
    
    init(result: Result<[Genre], any Error>) {
        self.result = result
    }
    
    func fetchGenres() async throws -> [Genre] {
        fetchCount += 1
        return try result.get()
    }
}

@MainActor
final class MockGenreListView: GenreListViewProtocol {
    private(set) var renderedStates: [ViewState<[GenreViewModel]>] = []
    
    func render(_ state: ViewState<[GenreViewModel]>) {
        renderedStates.append(state)
    }
}

@MainActor
final class MockGenreListRouter: GenreListRouterProtocol {
    private(set) var showGenres: [Genre] = []
    
    func showMovies(for genre: Genre) {
        showGenres.append(genre)
    }
}

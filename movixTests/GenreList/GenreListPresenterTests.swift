//
//  GenreListPresenterTests.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation
import Testing
@testable import movix

@MainActor
@Suite("GenreListPresenter")
struct GenreListPresenterTests {
    private let drama = Genre(id: 44, name: "Drama")
    private let action = Genre(id: 53, name: "Action")
    
    // SUT
    private func makeSUT(result: Result<[Genre], any Error>) -> (
        presenter: GenreListPresenter,
        view: MockGenreListView,
        interactor: MockGenreListInteractor,
        router: MockGenreListRouter
    ){
        let interactor = MockGenreListInteractor(result: result)
        let router = MockGenreListRouter()
        let view = MockGenreListView()
        let presenter = GenreListPresenter(interactor: interactor, router: router)
        
        presenter.view = view
        return (presenter, view, interactor, router)
    }
    
    @Test func viewDidLoadShowsLoadingThenGenres() async {
        let sut = makeSUT(result: .success([action, drama]))
        
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        #expect(sut.view.renderedStates == [
            .loading,
            .loaded([
                GenreViewModel(id: 53, title: "Action"),
                GenreViewModel(id: 44, title: "Drama")
            ])
        ])
    }
    
    @Test func `presenterDoesNotRetainItsView`() {
        let sut = makeSUT(result: .success([]))
        var view: MockGenreListView? = MockGenreListView()
        sut.presenter.view = view
        weak let weakView = view
        
        view = nil
        
        #expect(weakView == nil)
    }
    
    @Test func selectingAGenreToItsMovies() async {
        let sut = makeSUT(result: .success([action, drama]))
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        sut.presenter.didSelectGenre(id: 44)
        
        #expect(sut.router.showGenres == [drama])
    }
    
    @Test func pullToRefreshDoesNotShowLoading() async {
        let sut = makeSUT(result: .success([action]))
        sut.presenter.didPullToRefresh()
        await sut.presenter.loadTask?.value
        
        #expect(sut.view.renderedStates == [.loaded([
            GenreViewModel(id: 53, title: "Action")
        ])])
    }
    
    @Test func emptyResponseShowsEmptyState() async {
        let sut = makeSUT(result: .success([]))
        
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        #expect(sut.view.renderedStates == [
            .loading,
            .empty(message: "No genres are available right now.")
        ])
    }
    
    @Test func failureShowsErrorMessage() async {
        let sut = makeSUT(result: .failure(NetworkError.noInternet))
        
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        #expect(sut.view.renderedStates == [
            .loading,
            .error(message: NetworkError.noInternet.errorDescription!)
        ])
    }
    
    @Test func `retryAfterFailureCanSucceed`() async {
        let sut = makeSUT(result: .failure(NetworkError.timeout))
        
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        sut.interactor.result = .success([action])
        sut.presenter.didTapRetry()
        await sut.presenter.loadTask?.value
        
        #expect(sut.interactor.fetchCount == 2)
        #expect(sut.view.renderedStates.last == .loaded([GenreViewModel(id: 53, title: "Action")]))
    }

    @Test func `cancellationShowsNoError`() async {
        let sut = makeSUT(result: .failure(CancellationError()))
        
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        #expect(sut.view.renderedStates == [.loading])
    }
    
    @Test func selectingAnUnknownGenreDoesNothing() async {
        let sut = makeSUT(result: .success([action]))
        sut.presenter.viewDidLoad()
        await sut.presenter.loadTask?.value
        
        sut.presenter.didSelectGenre(id: 555)
        
        #expect(sut.router.showGenres.isEmpty)
    }
}

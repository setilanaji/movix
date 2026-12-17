//
//  GenreListBuilderTests.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit
import Testing
@testable import movix

@MainActor
@Suite("GenreListBuilder")
struct GenreListBuilderTests {
    @Test func buildGenreListScreen() {
        let api = StubAPIClient(response: .success(GenreListResponse(genres: [])))
        let screen = GenreListBuilder.build(apiClient: api)
        
        #expect(screen is GenreListViewController)
    }
    
    @Test func moduleIsFreeWhenTheScreenCloses() {
        let api = StubAPIClient(response: .success(GenreListResponse(genres: [])))
        weak var weakScreen: UIViewController?
        
        autoreleasepool {
            let screen = GenreListBuilder.build(apiClient: api)
            screen.loadViewIfNeeded()
            weakScreen = screen
        }
        
        #expect(weakScreen == nil)
    }
}

//
//  GenreDecodingTest.swift
//  movix
//
//  Created by Yudha on 15/12/26.
//

import Foundation
import Testing
@testable import movix

struct GenreDecodingTest {
    @Test func `decodeGenreList`() throws {
        let json = """
            { "genres": [ { "id": 15, "name": "action"} ] }
            """
        
        let response = try JSONDecoder().decode(GenreListResponse.self, from: Data(json.utf8))
        
        #expect(response.genres == [Genre(id: 15, name: "action")])
        
    }
    
    @Test func `failWhenMissing`() {
        let json = """
            {"genres":[{"id":15}]}
            """
        
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(GenreListResponse.self, from: Data(json.utf8))
        }
    }
}

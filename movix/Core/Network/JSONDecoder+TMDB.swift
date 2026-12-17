//
//  JSONDecoder+TMDB.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import Foundation

extension JSONDecoder {
    static var tmdb: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}

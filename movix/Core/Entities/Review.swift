//
//  Review.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import Foundation

struct Review: Decodable, Hashable, Identifiable, Sendable {
    let id: String
    let author: String
    let authorDetails: AuthorDetails
    let content: String
    let createdAt: String

    struct AuthorDetails: Decodable, Hashable, Sendable {
        let rating: Double?
    }
}

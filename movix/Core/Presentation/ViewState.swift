//
//  ViewState.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation

enum ViewState<Content> {
    case loading
    case loaded(Content)
    case empty(message: String)
    case error(message: String)
}

extension ViewState: Equatable where Content: Equatable {}

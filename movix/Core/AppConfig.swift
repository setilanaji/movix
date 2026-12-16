//
//  AppConfig.swift
//  movix
//
//  Created by Yudha on 16/12/26.
//

import Foundation

enum AppConfig {
    
    static var tmdbAccessToken: String? {
        guard
            let token = Bundle.main.object(forInfoDictionaryKey: "TMDBAccessToken") as? String,
            !token.isEmpty,
            !token.hasPrefix("$(")
        else { return nil }
        return token
    }
}

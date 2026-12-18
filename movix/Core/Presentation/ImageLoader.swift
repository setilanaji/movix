//
//  ImageLoader.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

actor ImageLoader {
    static let shared = ImageLoader()
    
    private let cache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func image(for url: URL) async -> UIImage? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        guard let (data, _) = try? await session.data(from: url),
              let image = UIImage(data: data)
        else { return nil }
        
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}

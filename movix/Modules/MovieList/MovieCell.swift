//
//  MovieCell.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

class MovieCell: UICollectionViewCell {
    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var yearLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    
    private var imageTask: Task<Void, Never>?
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        posterImageView.image = nil
    }
    
    func configure(with movie: MovieViewModel) {
        titleLabel.text = movie.title
        yearLabel.text = movie.year
        ratingLabel.text = movie.rating
        
        imageTask?.cancel()
        posterImageView.image = nil
        posterImageView.layer.cornerRadius = 6
        guard let url = movie.posterURL else { return }
        
        imageTask = Task { [weak self] in
            let image = await ImageLoader.shared.image(for: url)
            guard !Task.isCancelled else { return }
            self?.posterImageView.image = image
        }
    }

}

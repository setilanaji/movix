//
//  ReviewCell.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

final class ReviewCell: UICollectionViewCell {
    static let collapsedLineCount = 8

    @IBOutlet private(set) weak var authorLabel: UILabel!
    @IBOutlet private(set) weak var ratingLabel: UILabel!
    @IBOutlet private(set) weak var dateLabel: UILabel!
    @IBOutlet private(set) weak var contentLabel: UILabel!

    func configure(with review: ReviewViewModel, isExpanded: Bool) {
        authorLabel.text = review.author
        ratingLabel.text = review.rating
        ratingLabel.isHidden = review.rating == nil
        dateLabel.text = review.date
        dateLabel.isHidden = review.date == nil
        contentLabel.text = review.content
        contentLabel.numberOfLines = isExpanded ? 0 : Self.collapsedLineCount
    }
}

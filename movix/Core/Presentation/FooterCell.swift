//
//  FooterCell.swift
//  movix
//
//  Created by Yudha on 18/12/26.
//

import UIKit

final class FooterCell: UICollectionViewCell {
    var onRetry: (() -> Void)?
    
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    
    func configure(with footer: ListFooter) {
        switch footer {
        case .none:
            spinner.stopAnimating()
            messageLabel.isHidden = true
            retryButton.isHidden = true
        case .loading:
            spinner.startAnimating()
            messageLabel.isHidden = true
            retryButton.isHidden = true
        case .error(let message):
            spinner.stopAnimating()
            messageLabel.text = message
            messageLabel.isHidden = false
            retryButton.isHidden = false
        }
    }
    
    @IBAction private func retryTapped() {
        onRetry?()
    }

}

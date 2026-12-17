//
//  StateView.swift
//  movix
//
//  Created by Yudha on 17/12/26.
//

import UIKit

final class StateView: UIView {
    var onTapRetry: (() -> Void)?
    
    @IBOutlet private var contentView: UIView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        loadFromNib()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        loadFromNib()
    }
    
    private func loadFromNib() {
        Bundle.main.loadNibNamed("StateView", owner: self)
        contentView.frame = bounds
        contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(contentView)
    }
    
    func showLoading() {
        isHidden = false
        spinner.startAnimating()
        messageLabel.isHidden = true
        retryButton.isHidden = true
    }
    
    func hide() {
        spinner.stopAnimating()
        isHidden = true
    }
    
    func showMessage(_ message: String, retryable: Bool) {
        isHidden = false
        spinner.stopAnimating()
        messageLabel.text = message
        messageLabel.isHidden = false
        retryButton.isHidden = !retryable
    }
    
    @IBAction private func retryTapped() {
        onTapRetry?()
    }
}

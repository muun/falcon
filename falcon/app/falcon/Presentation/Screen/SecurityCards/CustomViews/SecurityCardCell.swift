//
//  SecurityCardCell.swift
//  falcon
//
//  Created by Federico Jordán on 20/01/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

final class SecurityCardCell: UICollectionViewCell {
    private let imageView = MuunImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.layer.cornerRadius = 10
        contentView.layer.masksToBounds = true

        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(imageURL: String) {
        imageView.image = nil
        imageView.downloadImage(link: imageURL)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.cancelDownload()
        imageView.image = nil
    }
}

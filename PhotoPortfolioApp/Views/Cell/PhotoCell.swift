//
//  PhotoCell.swift
//  PhotoPortfolioApp
//

import UIKit
import RxSwift

class PhotoCell: UICollectionViewCell {
    @IBOutlet weak var photoView: UIImageView!
    @IBOutlet weak var creatorLabel: UILabel!
    
    static let reuseID = "PhotoCell"
    private let disposeBag = DisposeBag()

    override func awakeFromNib() {
        super.awakeFromNib()

        photoView.contentMode = .scaleAspectFill
        photoView.layer.cornerRadius = 12
        photoView.clipsToBounds = true

        creatorLabel.numberOfLines = 1
        creatorLabel.textColor = .secondaryLabel
        creatorLabel.font = .systemFont(ofSize: 12)
        creatorLabel.lineBreakMode = .byTruncatingTail
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()

        photoView.image = nil
        creatorLabel.text = nil
    }
    
    func set(with photo: Photo) {
        creatorLabel.text = photo.creator ?? ""
        
        guard let imageURL = photo.thumbnail else {
            return
        }
        ImageService.shared.loadImage(with: imageURL)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] image in
                    self?.photoView.image = image
                },
                onFailure: { error in
                    print(error.localizedDescription)
                }
            )
            .disposed(by: disposeBag)
    }
}

//
//  PhotoPageContentViewController.swift
//  PhotoPortfolioApp
//

import UIKit
import RxSwift

class PhotoPageContentViewController: UIViewController {
    @IBOutlet weak var imageView: UIImageView!
    
    private let disposeBag = DisposeBag()
    var photo: Photo?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        imageView.contentMode = .scaleAspectFit
        loadImage()
    }
    
    private func loadImage() {
        guard let imageURL = photo?.url else {
            imageView.image = UIImage(systemName: "photo")
            return
        }
        ImageService.shared.loadImage(with: imageURL)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] image in
                    self?.imageView.image = image
                },
                onFailure: { error in
                    print(error.localizedDescription)
                }
            )
            .disposed(by: disposeBag)
    }
}

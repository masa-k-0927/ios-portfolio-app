//
//  ImageService.swift
//  PhotoPortfolioApp
//

import UIKit
import RxSwift

final class ImageService {
    static let shared = ImageService()
    
    private let session: URLSession
    private init(session: URLSession = .shared) {
        self.session = session
    }

    func loadImage(with url: URL) -> Single<UIImage> {
        Single.create { [weak self] observer in
            guard let self else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            let task = self.session.dataTask(with: url) { data, response, error in
                if error != nil {
                    observer(.failure(APIError.requestFailed))
                    return
                }
                guard let http = response as? HTTPURLResponse, let data else {
                    observer(.failure(APIError.requestFailed))
                    return
                }
                switch http.statusCode {
                case 200:
                    if let image = UIImage(data: data) {
                        observer(.success(image))
                    } else {
                        observer(.failure(APIError.requestFailed))
                    }
                    
                default:
                    observer(.failure(APIError.requestFailed))
                }
            }
            task.resume()
            return Disposables.create {
                task.cancel()
            }
        }
    }
}

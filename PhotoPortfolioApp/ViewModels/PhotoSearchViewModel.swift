//
//  PhotoSearchViewModel.swift
//  PhotoPortfolioApp
//

import Foundation
import RxSwift
import RxCocoa

enum PhotoSearchState {
    case idle
    case loading
    case success
    case empty
    case failure(String)
}

final class PhotoSearchViewModel {
    let query = BehaviorRelay<String>(value: "")
    let photos = BehaviorRelay<[Photo]>(value: [])
    let state = BehaviorRelay<PhotoSearchState>(value: .idle)

    private let api: PhotoRequest
    private let disposeBag = DisposeBag()
    private var isAuthenticated = false

    init(api: PhotoRequest) {
        self.api = api
        query.asObservable()
            .map {
                $0.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .distinctUntilChanged()
            .debounce(.milliseconds(450),
                      scheduler: MainScheduler.instance
            )
            .filter { !$0.isEmpty }
            .flatMapLatest { [weak self] term -> Observable<Event<[Photo]>> in
                guard let self else {
                    return .empty()
                }
                guard !term.isEmpty else {
                    self.photos.accept([])
                    self.state.accept(.idle)
                    return .empty()
                }
                self.photos.accept([])
                self.state.accept(.loading)

                let request: Single<[Photo]>

                if self.isAuthenticated {
                    request = self.api.search(query: term)
                } else {
                    request = self.api.authenticate()
                        .do(onSuccess: { [weak self] _ in
                            self?.isAuthenticated = true
                        })
                        .flatMap {
                            self.api.search(query: term)
                        }
                }
                return request
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }

                switch event {
                case .next(let items):
                    self.photos.accept(items)
                    if items.isEmpty {
                        self.state.accept(.empty)
                    } else {
                        self.state.accept(.success)
                    }

                case .error(let error):
                    self.isAuthenticated = false
                    self.photos.accept([])
                    self.state.accept(.failure(error.localizedDescription))

                case .completed:
                    break
                }
            })
            .disposed(by: disposeBag)
    }

    func search(_ term: String) {
        query.accept(term)
        if term.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            photos.accept([])
            state.accept(.idle)
        }
    }
}

//
//  PhotoRequest.swift
//  PhotoPortfolioApp
//

import Foundation
import RxSwift

final class PhotoRequest {
    private let session: URLSession
    private let clientID: String
    private let clientSecret: String
    private var accessToken: String?
    private var baseURL: URL? {
        URL(string: "https://api.openverse.org/v1")
    }
    
    init(clientID: String, clientSecret: String, session: URLSession = .shared) {
        self.clientID = clientID
        self.clientSecret = clientSecret
        self.session = session
    }
    
    func authenticate() -> Single<Void> {
        Single.create { [weak self] observer in
            guard let self else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            guard let url = self.baseURL, !self.clientID.isEmpty, !self.clientSecret.isEmpty else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            
            var request = URLRequest(url: url.appendingPathComponent("auth_tokens/token/"))
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            var components = URLComponents()
            components.queryItems = [
                URLQueryItem(name: "grant_type", value: "client_credentials"),
                URLQueryItem(name: "client_id", value: self.clientID),
                URLQueryItem(name: "client_secret", value: self.clientSecret)
            ]
            
            request.httpBody = components.percentEncodedQuery?.data(using: .utf8)
            
            let task = self.session.dataTask(with: request) { data, response, error in
                if error != nil {
                    observer(.failure(APIError.requestFailed));
                    return
                }
                guard let http = response as? HTTPURLResponse, let data else {
                    observer(.failure(APIError.requestFailed))
                    return
                }
                switch http.statusCode {
                case 200:
                    do {
                        let token = try JSONDecoder().decode(Token.self, from: data)
                        self.accessToken = token.accessToken
                        observer(.success(()))
                    } catch {
                        observer(.failure(APIError.requestFailed))
                    }
                    
                case 401:
                    observer(.failure(APIError.authenticationFailed))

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
    
    func search(query: String) -> Single<[Photo]> {
        Single.create { [weak self] observer in
            guard let self, let accessToken, let baseURL = self.baseURL else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            guard var components = URLComponents(url: baseURL.appendingPathComponent("images/"), resolvingAgainstBaseURL: false) else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            components.queryItems = [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "category", value: "photograph"),
                URLQueryItem(name: "page_size", value: "30")
            ]
            guard let url = components.url else {
                observer(.failure(APIError.invalidConfiguration))
                return Disposables.create()
            }
            
            var request = URLRequest(url: url)
            request.setValue(
                "Bearer \(accessToken)",
                forHTTPHeaderField: "Authorization"
            )
            let task = session.dataTask(with: request) { data, response, error in
                if let error {
                    observer(.failure(error));
                    return
                }
                guard let http = response as? HTTPURLResponse, let data else {
                    observer(.failure(APIError.requestFailed))
                    return
                }
                switch http.statusCode {
                case 200:
                    do {
                        let response = try JSONDecoder().decode(PhotoSearch.self, from: data)
                        observer(.success(response.results))
                    } catch {
                        observer(.failure(APIError.requestFailed))
                    }
                    
                case 401:
                    observer(.failure(APIError.authenticationFailed))
                    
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

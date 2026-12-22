//
//  Token.swift
//  PhotoPortfolioApp
//

import Foundation

nonisolated struct Token: Decodable {
    let accessToken: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
    }
}

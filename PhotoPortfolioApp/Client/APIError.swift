//
//  APIError.swift
//  PhotoPortfolioApp
//

import Foundation

enum APIError: LocalizedError {
    case invalidConfiguration
    case authenticationFailed
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            return "Missing API credentials"

        case .authenticationFailed:
            return "Authentication error"

        case .requestFailed:
            return "Network error"
        }
    }
}

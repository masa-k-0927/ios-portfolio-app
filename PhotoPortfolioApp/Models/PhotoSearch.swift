//
//  PhotoSearch.swift
//  PhotoPortfolioApp
//

import Foundation

nonisolated struct PhotoSearch: Decodable {
    let results: [Photo]
}

struct Photo: Decodable, Identifiable {
    let id: String
    let title: String?
    let creator: String?
    let url: URL?
    let thumbnail: URL?

    enum CodingKeys: String, CodingKey {
        case id, title, creator, url, thumbnail
    }
}

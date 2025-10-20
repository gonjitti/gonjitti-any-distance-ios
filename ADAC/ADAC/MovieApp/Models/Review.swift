// Licensed under the Any Distance Source-Available License
//
//  Review.swift
//  ADAC
//
//  Movie review data model
//

import Foundation

struct Review: Identifiable, Codable {
    let id: String
    let author: String
    let authorDetails: AuthorDetails?
    let content: String
    let createdAt: String?
    let updatedAt: String?
    let url: String?

    var formattedDate: String? {
        guard let createdAt = createdAt else { return nil }
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: createdAt) else { return nil }

        let displayFormatter = DateFormatter()
        displayFormatter.dateStyle = .medium
        displayFormatter.timeStyle = .none
        return displayFormatter.string(from: date)
    }

    enum CodingKeys: String, CodingKey {
        case id, author, content, url
        case authorDetails = "author_details"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct AuthorDetails: Codable {
    let name: String?
    let username: String?
    let avatarPath: String?
    let rating: Double?

    var avatarURL: URL? {
        guard let avatarPath = avatarPath, !avatarPath.isEmpty else { return nil }

        // TMDb avatar paths can be either a relative path or a full URL
        if avatarPath.hasPrefix("http") {
            // It's a Gravatar URL, remove the leading slash
            let cleanPath = avatarPath.hasPrefix("/") ? String(avatarPath.dropFirst()) : avatarPath
            return URL(string: cleanPath)
        } else {
            return URL(string: "https://image.tmdb.org/t/p/w200\(avatarPath)")
        }
    }

    enum CodingKeys: String, CodingKey {
        case name, username, rating
        case avatarPath = "avatar_path"
    }
}

struct ReviewsResponse: Codable {
    let id: Int
    let page: Int
    let results: [Review]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case id, page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

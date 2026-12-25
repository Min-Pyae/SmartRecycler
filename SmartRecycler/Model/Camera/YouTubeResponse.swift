//
//  YouTubeResponse.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

struct YouTubeResponse: Codable {
    let items: [Item]?

    struct Item: Codable {
        let id: ID
        let snippet: Snippet

        struct ID: Codable {
            let videoId: String?
        }

        struct Snippet: Codable {
            let title: String
            let thumbnails: Thumbnails
        }
    }
}

struct YouTubeAPIErrorResponse: Codable {
    struct APIError: Codable {
        let message: String
        let reason: String?
    }

    struct ErrorBody: Codable {
        let errors: [APIError]?
        let message: String?
    }

    let error: ErrorBody
}

extension YouTubeResponse.Item.Snippet {
    struct Thumbnails: Codable {
        let high: Thumbnail?
        let medium: Thumbnail?
        let `default`: Thumbnail?

        struct Thumbnail: Codable {
            let url: String
        }

        var bestURL: String? {
            high?.url ?? medium?.url ?? `default`?.url
        }
    }
}

extension YouTubeResponse.Item {
    func toVideo() -> Video? {
        guard let videoId = id.videoId, !videoId.isEmpty else { return nil }
        guard let thumbnailURL = snippet.thumbnails.bestURL else { return nil }

        return Video(
            id: videoId,
            title: snippet.title,
            thumbnailURL: thumbnailURL
        )
    }
}
//
//  YouTubeScanService.swift
//  SmartRecycler
//

import Foundation

enum YouTubeScanService {

    private static let resultLimit = 6
    private static let candidateLimit = 15

    static func fetchTutorials(object: String, completion: @escaping ([Video]) -> Void) {
        guard !Secrets.youtubeAPIKey.isEmpty else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        let videoQuery = RecycleContentSearch.youtubeQuery(for: object)
        searchCandidateIDs(query: videoQuery) { ids in
            guard !ids.isEmpty else {
                DispatchQueue.main.async { completion([]) }
                return
            }
            fetchRankedVideos(ids: ids, objectLabel: object) { videos in
                DispatchQueue.main.async { completion(videos) }
            }
        }
    }

    private static func searchCandidateIDs(query: String, completion: @escaping ([String]) -> Void) {
        guard var urlComps = URLComponents(string: "https://www.googleapis.com/youtube/v3/search") else {
            DispatchQueue.main.async { completion([]) }
            return
        }
        urlComps.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "key", value: Secrets.youtubeAPIKey),
            URLQueryItem(name: "maxResults", value: "\(candidateLimit)"),
            URLQueryItem(name: "order", value: "relevance"),
            URLQueryItem(name: "videoDefinition", value: "high"),
            URLQueryItem(name: "videoDuration", value: "medium"),
            URLQueryItem(name: "videoEmbeddable", value: "true"),
            URLQueryItem(name: "relevanceLanguage", value: "en"),
            URLQueryItem(name: "safeSearch", value: "strict"),
        ]

        guard let url = urlComps.url else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data,
                  let response = try? JSONDecoder().decode(YouTubeResponse.self, from: data),
                  let items = response.items else {
                DispatchQueue.main.async { completion([]) }
                return
            }
            let ids = items.compactMap(\.id.videoId).filter { !$0.isEmpty }
            DispatchQueue.main.async { completion(ids) }
        }.resume()
    }

    private static func fetchRankedVideos(ids: [String], objectLabel: String, completion: @escaping ([Video]) -> Void) {
        guard var urlComps = URLComponents(string: "https://www.googleapis.com/youtube/v3/videos") else {
            DispatchQueue.main.async { completion([]) }
            return
        }
        urlComps.queryItems = [
            URLQueryItem(name: "part", value: "snippet,statistics,contentDetails"),
            URLQueryItem(name: "id", value: ids.joined(separator: ",")),
            URLQueryItem(name: "key", value: Secrets.youtubeAPIKey),
        ]

        guard let url = urlComps.url else {
            DispatchQueue.main.async { completion([]) }
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data,
                  let response = try? JSONDecoder().decode(VideoDetailsResponse.self, from: data),
                  let items = response.items else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            var ranked = rankedVideos(from: items, objectLabel: objectLabel, strict: true)
            if ranked.count < 2 {
                ranked = rankedVideos(from: items, objectLabel: objectLabel, strict: false)
            }
            let videos = Array(ranked.prefix(resultLimit)).uniquedByID()
            DispatchQueue.main.async { completion(videos) }
        }.resume()
    }

    private static func rankedVideos(
        from items: [VideoDetailsResponse.Item],
        objectLabel: String,
        strict: Bool
    ) -> [Video] {
        items
            .compactMap { item -> (video: Video, score: Double)? in
                guard let video = item.toVideo(),
                      passesQualityGate(item: item, strict: strict) else { return nil }
                let score = qualityScore(item: item, objectLabel: objectLabel)
                return (video, score)
            }
            .sorted { $0.score > $1.score }
            .map(\.video)
    }

    private static func passesQualityGate(item: VideoDetailsResponse.Item, strict: Bool) -> Bool {
        let title = item.snippet.title.lowercased()
        if title.contains("#short") || title.contains(" shorts") { return false }

        let seconds = iso8601DurationSeconds(item.contentDetails.duration)
        if seconds < (strict ? 90 : 45) { return false }
        if strict, seconds > 1_800 { return false }

        let views = Int(item.statistics.viewCount ?? "") ?? 0
        if views < (strict ? 1_000 : 200) { return false }

        if strict, item.contentDetails.definition == "sd" { return false }

        return true
    }

    private static func qualityScore(item: VideoDetailsResponse.Item, objectLabel: String) -> Double {
        let title = item.snippet.title.lowercased()
        let itemName = objectLabel.scanDisplayName.lowercased()
        var score = 0.0

        let views = Double(Int(item.statistics.viewCount ?? "") ?? 0)
        score += log10(max(views, 1)) * 12

        let likes = Double(Int(item.statistics.likeCount ?? "") ?? 0)
        if views > 0 {
            score += min((likes / views) * 400, 40)
        }

        let seconds = iso8601DurationSeconds(item.contentDetails.duration)
        if (120 ... 720).contains(seconds) {
            score += 18
        } else if (90 ... 1_200).contains(seconds) {
            score += 8
        }

        let keywords = ["recycle", "recycling", "dispose", "disposal", "sustainab", "zero waste", "how to", "guide"]
        for word in keywords where title.contains(word) {
            score += 6
        }
        if title.contains(itemName) || title.contains(itemName.replacingOccurrences(of: " ", with: "")) {
            score += 14
        }

        if item.snippet.defaultAudioLanguage == "en" || item.snippet.defaultLanguage == "en" {
            score += 4
        }

        return score
    }

    /// Parses ISO-8601 durations such as `PT4M13S`.
    private static func iso8601DurationSeconds(_ duration: String) -> Int {
        let pattern = #"PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: duration, range: NSRange(duration.startIndex..., in: duration)) else {
            return 0
        }
        func int(at index: Int) -> Int {
            guard match.range(at: index).location != NSNotFound,
                  let range = Range(match.range(at: index), in: duration) else { return 0 }
            return Int(duration[range]) ?? 0
        }
        return int(at: 1) * 3600 + int(at: 2) * 60 + int(at: 3)
    }
}

private struct VideoDetailsResponse: Decodable {
    let items: [Item]?

    struct Item: Decodable {
        let id: String
        let snippet: Snippet
        let statistics: Statistics
        let contentDetails: ContentDetails

        struct Snippet: Decodable {
            let title: String
            let thumbnails: YouTubeResponse.Item.Snippet.Thumbnails
            let defaultLanguage: String?
            let defaultAudioLanguage: String?

            enum CodingKeys: String, CodingKey {
                case title, thumbnails, defaultLanguage, defaultAudioLanguage
            }
        }

        struct Statistics: Decodable {
            let viewCount: String?
            let likeCount: String?
        }

        struct ContentDetails: Decodable {
            let duration: String
            let definition: String?
        }

        func toVideo() -> Video? {
            guard let thumbnailURL = snippet.thumbnails.bestURL else { return nil }
            return Video(id: id, title: snippet.title, thumbnailURL: thumbnailURL)
        }
    }
}
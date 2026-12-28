//
//  CameraViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

class CameraViewModel: ObservableObject {

    @Published var videos = [Video]()
    @Published var relatedArticles = [Article]()
    @Published var scannedItemName = ""
    @Published var showDetailSheet = false
    @Published var lastFetchError: String?
    @Published var isLoadingVideos = false
    @Published var isLoadingRelatedArticles = false

    func fetchScanContent(object: String) {
        scannedItemName = object
        relatedArticles = []
        videos = []
        lastFetchError = nil
        showDetailSheet = true

        fetchVideos(searchQuery: object)
        fetchRelatedArticles(for: object)
    }

    private func fetchRelatedArticles(for object: String) {
        isLoadingRelatedArticles = true
        GuardianAPIService.searchRecycleArticles(for: object, pageSize: 6) { articles in
            self.relatedArticles = articles
            self.isLoadingRelatedArticles = false
        }
    }

    func fetchVideos(searchQuery: String) {
        guard !Secrets.youtubeAPIKey.isEmpty else {
            lastFetchError = "Add youtubeAPIKey to Secrets.plist"
            isLoadingVideos = false
            return
        }

        isLoadingVideos = true
        let videoQuery = RecycleContentSearch.youtubeQuery(for: searchQuery)

        var urlComps = URLComponents(string: "https://www.googleapis.com/youtube/v3/search")!
        urlComps.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "q", value: videoQuery),
            URLQueryItem(name: "key", value: Secrets.youtubeAPIKey),
            URLQueryItem(name: "maxResults", value: "8"),
            URLQueryItem(name: "order", value: "viewCount"),
            URLQueryItem(name: "videoDefinition", value: "high"),
            URLQueryItem(name: "videoEmbeddable", value: "true"),
            URLQueryItem(name: "relevanceLanguage", value: "en"),
            URLQueryItem(name: "safeSearch", value: "strict"),
        ]

        guard let url = urlComps.url else {
            isLoadingVideos = false
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoadingVideos = false

                if let error {
                    self.lastFetchError = error.localizedDescription
                    self.videos = []
                    return
                }

                guard let data else {
                    self.lastFetchError = "No data returned from YouTube."
                    self.videos = []
                    return
                }

                if let apiError = try? JSONDecoder().decode(YouTubeAPIErrorResponse.self, from: data) {
                    self.lastFetchError = apiError.error.message ?? apiError.error.errors?.first?.message ?? "YouTube API error"
                    self.videos = []
                    return
                }

                guard let response = try? JSONDecoder().decode(YouTubeResponse.self, from: data) else {
                    self.lastFetchError = "Could not read YouTube response."
                    self.videos = []
                    return
                }

                self.videos = (response.items ?? []).compactMap { $0.toVideo() }
                if self.videos.isEmpty {
                    self.lastFetchError = "No videos found for this item."
                }
            }
        }.resume()
    }
}

extension String {
    var scanDisplayName: String {
        replacingOccurrences(of: "_", with: " ")
            .split(separator: " ")
            .map { $0.capitalized }
            .joined(separator: " ")
    }
}
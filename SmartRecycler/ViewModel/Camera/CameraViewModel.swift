//
//  CameraViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

class CameraViewModel: ObservableObject {

    @Published var videos = [Video]()
    @Published var showDetailSheet = false
    @Published var lastFetchError: String?

    func fetchVideos(searchQuery: String) {
        guard !Secrets.youtubeAPIKey.isEmpty else {
            lastFetchError = "Add youtubeAPIKey to Secrets.plist"
            print(lastFetchError ?? "")
            return
        }

        lastFetchError = nil

        let item = searchQuery.scanDisplayName

        var urlComps = URLComponents(string: "https://www.googleapis.com/youtube/v3/search")!
        urlComps.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "q", value: "how to recycle \(item) DIY upcycle"),
            URLQueryItem(name: "key", value: Secrets.youtubeAPIKey),
            URLQueryItem(name: "maxResults", value: "8"),
            URLQueryItem(name: "order", value: "viewCount"),
            URLQueryItem(name: "videoDefinition", value: "high"),
            URLQueryItem(name: "videoEmbeddable", value: "true"),
            URLQueryItem(name: "relevanceLanguage", value: "en"),
            URLQueryItem(name: "safeSearch", value: "strict"),
        ]

        guard let url = urlComps.url else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error {
                    self.lastFetchError = error.localizedDescription
                    self.videos = []
                    self.showDetailSheet = true
                    return
                }

                guard let data else {
                    self.lastFetchError = "No data returned from YouTube."
                    self.videos = []
                    self.showDetailSheet = true
                    return
                }

                if let apiError = try? JSONDecoder().decode(YouTubeAPIErrorResponse.self, from: data) {
                    self.lastFetchError = apiError.error.message ?? apiError.error.errors?.first?.message ?? "YouTube API error"
                    self.videos = []
                    self.showDetailSheet = true
                    return
                }

                guard let response = try? JSONDecoder().decode(YouTubeResponse.self, from: data) else {
                    self.lastFetchError = "Could not read YouTube response."
                    self.videos = []
                    self.showDetailSheet = true
                    return
                }

                self.videos = (response.items ?? []).compactMap { $0.toVideo() }
                if self.videos.isEmpty {
                    self.lastFetchError = "No embeddable videos found for this item."
                }
                self.showDetailSheet = true
            }
        }.resume()
    }
}

extension String {
    /// Turns model labels like `water_bottle` into `Water Bottle`.
    var scanDisplayName: String {
        replacingOccurrences(of: "_", with: " ")
            .split(separator: " ")
            .map { word in
                word.capitalized
            }
            .joined(separator: " ")
    }
}
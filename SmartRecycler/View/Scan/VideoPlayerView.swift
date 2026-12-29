//
//  ScanDetailView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI
import WebKit

struct VideoPlayerView: View {
    let videoID: String

    private var sanitizedVideoID: String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_-"))
        return String(videoID.unicodeScalars.filter { allowed.contains($0) })
    }

    private var watchURL: URL? {
        guard !sanitizedVideoID.isEmpty else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(sanitizedVideoID)")
    }

    var body: some View {
        VideoPlayerWebView(videoID: sanitizedVideoID)
            .navigationTitle("Related video")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.black)
            .toolbar {
                if let watchURL {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink(value: InAppWebDestination(url: watchURL, title: "YouTube")) {
                            Label("YouTube", systemImage: "safari")
                        }
                    }
                }
            }
            .navigationDestination(for: InAppWebDestination.self) { destination in
                InAppWebScreen(url: destination.url, title: destination.title)
            }
    }
}

struct VideoPlayerWebView: UIViewRepresentable {

    var videoID: String

    /// YouTube requires a non-YouTube HTTPS Referer (bundle ID). Using youtube.com as baseURL causes error 152-4.
    private static var embedReferrer: String {
        let bundleId = (Bundle.main.bundleIdentifier ?? "com.chris.min.SmartRecycler").lowercased()
        return "https://\(bundleId)"
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        return webView
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.stopLoading()
        uiView.navigationDelegate = nil
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard !videoID.isEmpty, context.coordinator.loadedVideoID != videoID else { return }
        context.coordinator.loadedVideoID = videoID

        let referrer = Self.embedReferrer
        guard var components = URLComponents(string: "https://www.youtube.com/embed/\(videoID)") else { return }
        components.queryItems = [
            URLQueryItem(name: "playsinline", value: "1"),
            URLQueryItem(name: "rel", value: "0"),
            URLQueryItem(name: "modestbranding", value: "1"),
            URLQueryItem(name: "origin", value: referrer),
        ]

        guard let embedURL = components.url else { return }

        var request = URLRequest(url: embedURL)
        request.setValue(referrer, forHTTPHeaderField: "Referer")
        request.setValue("strict-origin-when-cross-origin", forHTTPHeaderField: "Referrer-Policy")
        uiView.load(request)
    }

    final class Coordinator {
        var loadedVideoID: String?
    }
}
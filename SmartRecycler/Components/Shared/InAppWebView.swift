//
//  InAppWebView.swift
//  SmartRecycler
//

import SwiftUI
import WebKit

struct InAppWebDestination: Hashable {
    let url: URL
    let title: String
}

struct InAppWebScreen: View {
    let url: URL
    var title: String = ""

    @State private var isLoading = true

    var body: some View {
        ZStack {
            AppWebView(url: url, isLoading: $isLoading)

            if isLoading {
                ProgressView("Loading…")
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}

struct AppWebView: UIViewRepresentable {
    var url: URL
    @Binding var isLoading: Bool

    private static let mobileSafariUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.customUserAgent = Self.mobileSafariUserAgent
        webView.navigationDelegate = context.coordinator
        context.coordinator.lastRequestedURL = url
        load(url, in: webView)
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard context.coordinator.lastRequestedURL != url else { return }
        context.coordinator.lastRequestedURL = url
        load(url, in: uiView)
    }

    private func load(_ url: URL, in webView: WKWebView) {
        var request = URLRequest(url: url)
        request.setValue(Self.mobileSafariUserAgent, forHTTPHeaderField: "User-Agent")
        webView.load(request)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var isLoading: Bool
        var lastRequestedURL: URL?

        init(isLoading: Binding<Bool>) {
            _isLoading = isLoading
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading = false
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            isLoading = false
        }
    }
}

struct InAppWebLink<Label: View>: View {
    let destination: InAppWebDestination
    @ViewBuilder var label: () -> Label

    var body: some View {
        NavigationLink(value: destination) {
            label()
        }
    }
}
//
//  NewsViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 01/04/2024.
//

import Foundation

@MainActor
class ArticlesViewModel: ObservableObject {

    @Published var articles = [Article]()
    @Published private(set) var isLoading = false
    @Published private(set) var hasCompletedInitialFetch = false

    var showsLoadingPlaceholder: Bool {
        articles.isEmpty && (isLoading || !hasCompletedInitialFetch)
    }

    func fetchArticles() {
        isLoading = true
        GuardianAPIService.fetchEnvironmentFeed(pageSize: 50) { results in
            Task { @MainActor in
                self.articles = results.uniquedByURL()
                self.isLoading = false
                self.hasCompletedInitialFetch = true
            }
        }
    }
}
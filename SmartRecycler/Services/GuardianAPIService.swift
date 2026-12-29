//
//  GuardianAPIService.swift
//  SmartRecycler
//

import Foundation

enum GuardianAPIService {

  static func searchRecycleArticles(
    for object: String,
    pageSize: Int = 6,
    completion: @escaping ([Article]) -> Void
  ) {
    let queries = RecycleContentSearch.guardianQueries(for: object)
    searchWithFallback(queries: queries, index: 0, pageSize: pageSize, completion: completion)
  }

  private static func searchWithFallback(
    queries: [String],
    index: Int,
    pageSize: Int,
    completion: @escaping ([Article]) -> Void
  ) {
    guard index < queries.count else {
      searchWithoutSectionRestriction(objectQueries: queries, pageSize: pageSize, completion: completion)
      return
    }

    searchArticles(query: queries[index], pageSize: pageSize, environmentSectionOnly: true) { articles in
      if articles.isEmpty {
        searchWithFallback(queries: queries, index: index + 1, pageSize: pageSize, completion: completion)
      } else {
        completion(articles)
      }
    }
  }

  /// Broader Guardian search when environment-section queries return nothing.
  private static func searchWithoutSectionRestriction(
    objectQueries: [String],
    pageSize: Int,
    completion: @escaping ([Article]) -> Void
  ) {
    guard let query = objectQueries.first else {
      DispatchQueue.main.async { completion([]) }
      return
    }
    searchArticles(query: query, pageSize: pageSize, environmentSectionOnly: false, completion: completion)
  }

  static func searchArticles(
    query: String,
    pageSize: Int = 5,
    environmentSectionOnly: Bool = true,
    completion: @escaping ([Article]) -> Void
  ) {
    guard !Secrets.guardianAPIKey.isEmpty else {
      DispatchQueue.main.async { completion([]) }
      return
    }

    guard var components = URLComponents(string: "https://content.guardianapis.com/search") else {
      DispatchQueue.main.async { completion([]) }
      return
    }
    var items: [URLQueryItem] = [
      URLQueryItem(name: "q", value: query),
      URLQueryItem(name: "show-fields", value: "thumbnail,trailText"),
      URLQueryItem(name: "order-by", value: "relevance"),
      URLQueryItem(name: "page-size", value: "\(pageSize)"),
      URLQueryItem(name: "api-key", value: Secrets.guardianAPIKey),
    ]
    if environmentSectionOnly {
      items.insert(URLQueryItem(name: "section", value: "environment"), at: 1)
    }
    components.queryItems = items

    guard let url = components.url else {
      DispatchQueue.main.async { completion([]) }
      return
    }

    URLSession.shared.dataTask(with: url) { data, _, _ in
      let articles: [Article]
      if let data,
         let response = try? JSONDecoder().decode(Response.self, from: data) {
        articles = response.response.results.uniquedByURL()
      } else {
        articles = []
      }
      DispatchQueue.main.async {
        completion(articles)
      }
    }.resume()
  }

  /// Tag feed used by the Articles tab.
  static func fetchEnvironmentFeed(pageSize: Int = 50, completion: @escaping ([Article]) -> Void) {
    guard !Secrets.guardianAPIKey.isEmpty else {
      DispatchQueue.main.async { completion([]) }
      return
    }

    guard var components = URLComponents(string: "https://content.guardianapis.com/search") else {
      DispatchQueue.main.async { completion([]) }
      return
    }
    components.queryItems = [
      URLQueryItem(name: "tag", value: "environment/recycling"),
      URLQueryItem(name: "show-fields", value: "thumbnail"),
      URLQueryItem(name: "page-size", value: "\(min(max(pageSize, 1), 50))"),
      URLQueryItem(name: "api-key", value: Secrets.guardianAPIKey),
    ]

    guard let url = components.url else {
      DispatchQueue.main.async { completion([]) }
      return
    }

    URLSession.shared.dataTask(with: url) { data, _, _ in
      let articles: [Article]
      if let data,
         let response = try? JSONDecoder().decode(Response.self, from: data) {
        articles = response.response.results.uniquedByURL()
      } else {
        articles = []
      }
      DispatchQueue.main.async { completion(articles) }
    }.resume()
  }
}
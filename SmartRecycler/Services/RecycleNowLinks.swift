//
//  RecycleNowLinks.swift
//  SmartRecycler
//

import Foundation

enum RecycleNowLinks {

    static let itemDirectory =
        URL(string: "https://www.recyclenow.com/recycle-an-item")
        ?? URL(string: "https://www.recyclenow.com")
        ?? URL(fileURLWithPath: "/")

    /// Matches on-site search: `https://www.recyclenow.com/?search=mugs`
    static func searchURL(for rawQuery: String) -> URL {
        let term = rawQuery
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.recyclenow.com"
        components.path = "/"
        components.queryItems = [URLQueryItem(name: "search", value: term)]

        return components.url ?? itemDirectory
    }
}
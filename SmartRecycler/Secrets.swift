//
//  Secrets.swift
//  SmartRecycler
//
//  Loads API keys from Secrets.plist (gitignored; not committed).
//

import Foundation

enum Secrets {
    private static let values: [String: String] = {
        guard
            let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String]
        else {
            return [:]
        }
        return plist
    }()

    static var guardianAPIKey: String { value(for: "guardianAPIKey") }
    static var youtubeAPIKey: String { value(for: "youtubeAPIKey") }

    private static func value(for key: String) -> String {
        values[key]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
}
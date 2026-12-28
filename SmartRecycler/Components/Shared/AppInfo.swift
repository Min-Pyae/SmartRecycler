//
//  AppInfo.swift
//  SmartRecycler
//

import Foundation

enum AppInfo {
    static var marketingVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "N/A"
    }

    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "N/A"
    }

    static var versionDisplay: String {
        "\(marketingVersion) (\(buildNumber))"
    }
}
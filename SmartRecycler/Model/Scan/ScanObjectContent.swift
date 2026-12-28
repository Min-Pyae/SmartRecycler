//
//  ScanObjectContent.swift
//  SmartRecycler
//

import Foundation

struct WikipediaSummary: Equatable {
    let title: String
    let extract: String
    let pageURL: URL
}

struct TextSection: Equatable {
    let body: String
    let bullets: [String]
    var externalLink: URL?
    var externalLinkTitle: String?
}

struct ScanObjectContent {
    let objectLabel: String
    var objectDescription: WikipediaSummary?
    /// Full Home-tab material guide when classification matches plastic, paper, etc.
    var homeMaterial: Material?
    var materialSection: TextSection?
    var recyclingSection: TextSection?
    var reuseSuggestions: [String] = []
    var environmentalSection: TextSection?
    var articles: [Article] = []
    var videos: [Video] = []
    var specialDisposal: SpecialDisposalGuide?

    var displayName: String { objectLabel.scanDisplayName }

    var hasRecyclingContent: Bool {
        specialDisposal != nil || recyclingSection != nil
    }

    var hasMaterialContent: Bool {
        homeMaterial != nil || materialSection != nil
    }

    /// Any user-visible section with data.
    var hasAnySection: Bool {
        objectDescription != nil
            || hasMaterialContent
            || hasRecyclingContent
            || !reuseSuggestions.isEmpty
            || environmentalSection != nil
            || !articles.isEmpty
            || !videos.isEmpty
    }
}
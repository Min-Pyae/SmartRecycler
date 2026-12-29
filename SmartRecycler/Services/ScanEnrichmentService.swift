//
//  ScanEnrichmentService.swift
//  SmartRecycler
//

import Foundation

enum ScanEnrichmentService {

    static func fetch(object: String, matchedMaterial: Material?, completion: @escaping (ScanObjectContent) -> Void) {
        let searchTerm = object.scanDisplayName

        var base = ScanObjectContent(objectLabel: object)
        base.homeMaterial = matchedMaterial
        base.specialDisposal = SpecialDisposalTips.guide(for: object)
        base.reuseSuggestions = ScanKnowledgeBase.reuseSuggestions(for: object, matchedMaterial: matchedMaterial)
        base.recyclingSection = ScanKnowledgeBase.recyclingSection(for: object, matchedMaterial: matchedMaterial)
        base.environmentalSection = ScanKnowledgeBase.environmentalSection(for: object)

        if matchedMaterial == nil {
            base.materialSection = ScanKnowledgeBase.materialSection(for: object, matchedMaterial: nil)
        }

        let lock = NSLock()
        var summary: WikipediaSummary?
        var wikidataMaterials: [String] = []
        var articles: [Article] = []
        var videos: [Video] = []

        let group = DispatchGroup()

        group.enter()
        WikipediaWikidataService.fetchSummary(searchTerm: searchTerm) { fetchedSummary, materials in
            lock.lock()
            summary = fetchedSummary
            wikidataMaterials = materials
            lock.unlock()
            group.leave()
        }

        group.enter()
        GuardianAPIService.searchRecycleArticles(for: object, pageSize: 6) { fetchedArticles in
            lock.lock()
            articles = fetchedArticles
            lock.unlock()
            group.leave()
        }

        group.enter()
        YouTubeScanService.fetchTutorials(object: object) { fetchedVideos in
            lock.lock()
            videos = fetchedVideos
            lock.unlock()
            group.leave()
        }

        group.notify(queue: .main) {
            base.objectDescription = summary
            base.articles = articles.uniquedByURL()
            base.videos = videos.uniquedByID()

            if base.homeMaterial == nil, !wikidataMaterials.isEmpty {
                base.materialSection = ScanKnowledgeBase.materialSection(
                    for: object,
                    matchedMaterial: nil,
                    supplementalBullets: wikidataMaterials
                )
            } else if base.homeMaterial == nil, base.materialSection == nil {
                base.materialSection = ScanKnowledgeBase.materialSection(for: object, matchedMaterial: nil)
            }

            completion(base)
        }
    }
}
//
//  WikipediaWikidataService.swift
//  SmartRecycler
//

import Foundation

enum WikipediaWikidataService {

    static func fetchSummary(searchTerm: String, completion: @escaping (WikipediaSummary?, [String]) -> Void) {
        resolvePageTitle(searchTerm: searchTerm) { title in
            let lookup = title ?? searchTerm
            fetchPageSummary(title: lookup) { summary, wikibaseID in
                guard let summary else {
                    completion(nil, [])
                    return
                }
                guard let wikibaseID else {
                    completion(summary, [])
                    return
                }
                fetchWikidataMaterialLabels(itemID: wikibaseID, completion: { materials in
                    completion(summary, materials)
                })
            }
        }
    }

    private struct SummaryPayload: Decodable {
        let title: String
        let extract: String
        let content_urls: ContentURLs?
        let wikibase_item: String?
        struct ContentURLs: Decodable {
            let desktop: Desktop?
            struct Desktop: Decodable { let page: String }
        }
    }

    private static func resolvePageTitle(searchTerm: String, completion: @escaping (String?) -> Void) {
        guard var components = URLComponents(string: "https://en.wikipedia.org/w/api.php") else {
            completion(nil)
            return
        }
        components.queryItems = [
            URLQueryItem(name: "action", value: "opensearch"),
            URLQueryItem(name: "search", value: searchTerm),
            URLQueryItem(name: "limit", value: "1"),
            URLQueryItem(name: "namespace", value: "0"),
            URLQueryItem(name: "format", value: "json"),
        ]
        guard let url = components.url else {
            completion(nil)
            return
        }

        MediaWikiHTTP.data(from: url) { data in
            guard let data,
                  let array = try? JSONSerialization.jsonObject(with: data) as? [Any],
                  array.count > 2,
                  let titles = array[1] as? [String],
                  let first = titles.first,
                  !first.isEmpty else {
                completion(nil)
                return
            }
            completion(first)
        }
    }

    private static func fetchPageSummary(
        title: String,
        completion: @escaping (WikipediaSummary?, String?) -> Void
    ) {
        let encoded = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? title
        guard let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/\(encoded)") else {
            completion(nil, nil)
            return
        }

        MediaWikiHTTP.data(from: url) { data in
            guard let data,
                  let payload = try? JSONDecoder().decode(SummaryPayload.self, from: data),
                  !payload.extract.isEmpty,
                  let pageString = payload.content_urls?.desktop?.page,
                  let pageURL = URL(string: pageString) else {
                completion(nil, nil)
                return
            }
            let summary = WikipediaSummary(
                title: payload.title,
                extract: payload.extract,
                pageURL: pageURL
            )
            completion(summary, payload.wikibase_item)
        }
    }

    private static func fetchWikidataMaterialLabels(itemID: String, completion: @escaping ([String]) -> Void) {
        guard let url = URL(string: "https://www.wikidata.org/wiki/Special:EntityData/\(itemID).json") else {
            completion([])
            return
        }

        MediaWikiHTTP.jsonObject(from: url) { json in
            guard let json,
                  let entities = json["entities"] as? [String: Any],
                  let entity = entities[itemID] as? [String: Any],
                  let claims = entity["claims"] as? [String: Any] else {
                completion([])
                return
            }

            var materialIDs: [String] = []
            for property in ["P186", "P2079"] {
                guard let statements = claims[property] as? [[String: Any]] else { continue }
                for statement in statements.prefix(3) {
                    guard let mainsnak = statement["mainsnak"] as? [String: Any],
                          let datavalue = mainsnak["datavalue"] as? [String: Any],
                          let value = datavalue["value"] as? [String: Any],
                          let id = value["id"] as? String else { continue }
                    materialIDs.append(id)
                }
            }

            guard !materialIDs.isEmpty else {
                completion([])
                return
            }

            resolveEntityLabels(ids: materialIDs, completion: completion)
        }
    }

    private static func resolveEntityLabels(ids: [String], completion: @escaping ([String]) -> Void) {
        guard var components = URLComponents(string: "https://www.wikidata.org/w/api.php") else {
            completion([])
            return
        }
        components.queryItems = [
            URLQueryItem(name: "action", value: "wbgetentities"),
            URLQueryItem(name: "ids", value: ids.joined(separator: "|")),
            URLQueryItem(name: "props", value: "labels"),
            URLQueryItem(name: "languages", value: "en"),
            URLQueryItem(name: "format", value: "json"),
        ]
        guard let url = components.url else {
            completion([])
            return
        }

        MediaWikiHTTP.jsonObject(from: url) { json in
            guard let json,
                  let entities = json["entities"] as? [String: Any] else {
                completion([])
                return
            }
            let labels: [String] = ids.compactMap { id in
                guard let entity = entities[id] as? [String: Any],
                      let labelMap = entity["labels"] as? [String: Any],
                      let en = labelMap["en"] as? [String: Any],
                      let value = en["value"] as? String else { return nil }
                return value
            }
            completion(labels)
        }
    }
}
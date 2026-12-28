//
//  RecycleContentSearch.swift
//  SmartRecycler
//

import Foundation

enum RecycleContentSearch {

  /** Guardian `q` strings, most specific first. */
  static func guardianQueries(for object: String) -> [String] {
    let item = object.scanDisplayName

    if SpecialDisposalTips.isLikelyElectronics(object) {
      return [
        "\"\(item)\" AND (\"e-waste\" OR recycling OR disposal)",
        "\(item) electronic waste environment",
        "ewaste recycling technology",
      ]
    }

    return [
      "\"\(item)\" AND (recycle OR recycling OR \"zero waste\" OR disposal)",
      "recycling \(item) environment sustainability",
      "\(item) plastic glass paper metal recycle",
    ]
  }

  static func youtubeQuery(for object: String) -> String {
    let item = object.scanDisplayName
    if SpecialDisposalTips.isLikelyElectronics(object) {
      return "\(item) e-waste recycle dispose responsibly"
    }
    return "\(item) how to recycle properly dispose"
  }

  /// Optional in-app material tips (plastic, paper, metal, glass) from the object name.
  static func homeMaterialName(for object: String) -> String? {
    RecycleMaterialHints.material(for: object)
  }
}

enum RecycleMaterialHints {

  private static let keywords: [String: [String]] = [
    "plastic": ["plastic", "bottle", "water bottle", "bag", "container", "cup", "jug", "straw", "polyester"],
    "glass": ["glass", "wine bottle", "beer bottle", "goblet", "vase", "pitcher", "jar"],
    "metal": ["can", "tin", "aluminum", " aluminium", "metal", "pot", "pan", "kettle", "fork", "spoon", "knife"],
    "paper": ["paper", "cardboard", "envelope", "book", "notebook", "newspaper", "carton", "tissue", "carton"],
  ]

  static func material(for object: String) -> String? {
    let label = object.lowercased()
    var best: (name: String, score: Float)?

    for (material, words) in keywords {
      let hits = words.filter { label.contains($0) }.count
      guard hits > 0 else { continue }
      let score = Float(hits)
      if best == nil || score > best!.score {
        best = (material, score)
      }
    }
    return best?.name
  }
}
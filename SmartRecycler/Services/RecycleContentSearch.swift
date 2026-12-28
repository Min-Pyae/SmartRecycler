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
      return "\(item) e-waste recycling guide how to dispose"
    }
    return "\(item) recycling guide how to recycle at home"
  }

  /// Maps scan labels to Home material categories (plastic, paper, metal, glass).
  static func homeMaterialName(for object: String) -> String? {
    RecycleMaterialHints.material(for: object)
  }
}

enum RecycleMaterialHints {

  private static let keywords: [String: [String]] = [
    "plastic": [
      "plastic", "polyester", "nylon", "acrylic", "polystyrene", "styrofoam",
      "bottle", "water bottle", "soda bottle", "detergent", "shampoo", "lotion",
      "soap bottle", "squeeze bottle", "pump bottle", "jug", "container", "tub",
      "tray", "pot", "yogurt", "margarine", "takeaway", "clamshell", "blister",
      "bag", "carrier bag", "shopping bag", "wrapper", "film", "cling", "straw",
      "cup", "lid", "cap", "cutlery", "fork", "spoon", "knife", "comb", "brush",
      "toy", "bucket", "crate", "hanger", "pipe", "bin liner", "food packaging",
      "microwave meal", "ready meal", "six pack", "multi pack",
    ],
    "glass": [
      "glass", "wine bottle", "beer bottle", "soda bottle", "drink bottle",
      "beer glass", "wine glass", "champagne", "cocktail", "tumbler", "goblet",
      "pitcher", "carafe", "decanter", "vase", "jar", "mason jar", "jam jar",
      "sauce jar", "pickle jar", "preserve", "condiment jar", "olive jar",
      "bottle", "pint glass", "shot glass", "drinking glass", "flask",
      "terrine", "casserole dish",
    ],
    "metal": [
      "metal", "aluminum", "aluminium", "steel", "iron", "tin", "can", "tin can",
      "soda can", "beer can", "food can", "aerosol", "spray can", "paint can",
      "foil", "aluminum foil", "tray", "baking tray", "baking sheet", "pan",
      "pot", "kettle", "wok", "skillet", "saucepan", "colander", "whisk", "ladle",
      "fork", "spoon", "knife", "cutlery", "utensil", "silverware", "key", "wire",
      "chain", "nail", "screw", "bolt", "spring", "wrench", "pliers", "scissors",
      "razor", "blade", "hubcap", "chrome", "brass", "copper", "cast iron",
      "grater", "sieve", "colander", "thermos", "flask", "lunch box",
    ],
    "paper": [
      "paper", "cardboard", "card", "carton", "box", "cereal box", "egg carton",
      "pizza box", "shipping box", "corrugated", "envelope", "mail", "junk mail",
      "newspaper", "magazine", "catalog", "catalogue", "brochure", "flyer",
      "leaflet", "poster", "book", "paperback", "hardcover", "notebook",
      "notepad", "journal", "diary", "printer paper", "office paper",
      "tissue", "tissue box", "paper towel", "kitchen roll", "toilet roll",
      "wrapping paper", "gift wrap", "parcel", "receipt", "ticket", "tag",
      "label", "paper bag", "carrier bag",
    ],
  ]

  static func material(for object: String) -> String? {
    let label = object
      .lowercased()
      .replacingOccurrences(of: "_", with: " ")

    var best: (name: String, score: Float)?

    for (material, words) in keywords {
      var score: Float = 0
      for word in words where label.contains(word) {
        score += Float(max(word.count, 1))
      }
      guard score > 0 else { continue }
      if best == nil || score > best!.score {
        best = (material, score)
      }
    }
    return best?.name
  }
}
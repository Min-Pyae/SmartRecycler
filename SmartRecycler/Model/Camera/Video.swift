//
//  Video.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

struct Video: Identifiable, Hashable {
    var id: String
    var title: String
    let thumbnailURL: String
}

extension Array where Element == Video {
    func uniquedByID() -> [Video] {
        var seen = Set<String>()
        return filter { seen.insert($0.id).inserted }
    }
}

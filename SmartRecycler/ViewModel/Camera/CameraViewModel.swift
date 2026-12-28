//
//  CameraViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

class CameraViewModel: ObservableObject {

    @Published var scanContent: ScanObjectContent?
    @Published var scannedItemName = ""
    @Published var showDetailSheet = false
    @Published var isLoadingScanContent = false

    func fetchScanContent(object: String, matchedMaterial: Material?) {
        scannedItemName = object
        scanContent = nil
        showDetailSheet = true
        isLoadingScanContent = true

        ScanEnrichmentService.fetch(object: object, matchedMaterial: matchedMaterial) { content in
            self.scanContent = content
            self.isLoadingScanContent = false
        }
    }
}

extension String {
    var scanDisplayName: String {
        replacingOccurrences(of: "_", with: " ")
            .split(separator: " ")
            .map { $0.capitalized }
            .joined(separator: " ")
    }
}
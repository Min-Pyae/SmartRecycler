//
//  CameraViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import Foundation

@MainActor
class CameraViewModel: ObservableObject {

    @Published var scanContent: ScanObjectContent?
    @Published var scannedItemName = ""
    @Published var showDetailSheet = false
    @Published var isLoadingScanContent = false

    private var fetchGeneration = 0

    func fetchScanContent(object: String, matchedMaterial: Material?) {
        fetchGeneration += 1
        let generation = fetchGeneration

        scannedItemName = object
        scanContent = nil
        showDetailSheet = true
        isLoadingScanContent = true

        ScanEnrichmentService.fetch(object: object, matchedMaterial: matchedMaterial) { content in
            Task { @MainActor in
                guard generation == self.fetchGeneration else { return }
                self.scanContent = content
                self.isLoadingScanContent = false
            }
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
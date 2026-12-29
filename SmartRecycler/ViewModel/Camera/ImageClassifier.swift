//
//  ImageClassification.swift
//  SeeFood
//
//  Created by Leon Wei on 5/31/21.
//

import SwiftUI
import UIKit

@MainActor
class ImageClassifier: ObservableObject {

    @Published private(set) var object: String?

    private var detectGeneration = 0

    func detect(uiImage: UIImage) {
        detectGeneration += 1
        let generation = detectGeneration
        let image = uiImage.downsampledForClassification()

        Task {
            let label = await Task.detached(priority: .userInitiated) {
                guard let ciImage = UIImageOrientationHelper.ciImage(from: image) else { return nil as String? }
                var classifier = Classifier()
                classifier.classify(ciImage: ciImage)
                return classifier.object
            }.value

            guard generation == detectGeneration else { return }
            object = label
        }
    }

    func reset() {
        detectGeneration += 1
        object = nil
    }
}

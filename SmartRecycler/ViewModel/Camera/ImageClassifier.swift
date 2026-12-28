//
//  ImageClassification.swift
//  SeeFood
//
//  Created by Leon Wei on 5/31/21.
//

import SwiftUI
import UIKit

class ImageClassifier: ObservableObject {

    @Published private(set) var object: String?

    private var classifier = Classifier()

    func detect(uiImage: UIImage) {
        guard let ciImage = UIImageOrientationHelper.ciImage(from: uiImage) else { return }

        var next = classifier
        next.classify(ciImage: ciImage)
        classifier = next

        DispatchQueue.main.async {
            self.object = next.object
        }
    }

    func reset() {
        object = nil
        classifier = Classifier()
    }
}
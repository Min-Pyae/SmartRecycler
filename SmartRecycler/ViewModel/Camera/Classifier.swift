//
//  Classifier.swift
//  SeeFood
//
//  Created by Leon Wei on 5/31/21.
//

import CoreML
import Vision
import CoreImage
import UIKit

/// Identifies the scanned item with MobileNet only. Recycling guidance comes from online content.
struct Classifier {

    private static let mobileNetModel: VNCoreMLModel? = {
        guard let model = try? MobileNetV2(configuration: MLModelConfiguration()).model,
              let visionModel = try? VNCoreMLModel(for: model) else { return nil }
        return visionModel
    }()

    private static let minimumLabelConfidence: Float = 0.12

    var object: String?

    mutating func classify(ciImage: CIImage) {
        object = classifyObjectLabel(ciImage: ciImage)
    }

    private func classifyObjectLabel(ciImage: CIImage) -> String? {
        guard let model = Self.mobileNetModel else { return nil }
        guard let results = runClassification(model: model, ciImage: ciImage, topK: 3) else { return nil }

        guard let top = results.first, top.confidence >= Self.minimumLabelConfidence else { return nil }

        guard let label = top.identifier.split(separator: ",").first?
            .trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        return String(label)
    }

    private func runClassification(
        model: VNCoreMLModel,
        ciImage: CIImage,
        topK: Int
    ) -> [VNClassificationObservation]? {
        let request = VNCoreMLRequest(model: model)
        request.imageCropAndScaleOption = .centerCrop

        let handler = VNImageRequestHandler(ciImage: ciImage, orientation: .up, options: [:])
        try? handler.perform([request])

        guard let results = request.results as? [VNClassificationObservation] else { return nil }
        return Array(results.prefix(topK))
    }
}

enum UIImageOrientationHelper {

    static func ciImage(from uiImage: UIImage) -> CIImage? {
        guard let cgImage = uiImage.cgImage else {
            return CIImage(image: uiImage)
        }

        let ci = CIImage(cgImage: cgImage)
        return ci.oriented(forExifOrientation: exifOrientation(from: uiImage.imageOrientation))
    }

    private static func exifOrientation(from orientation: UIImage.Orientation) -> Int32 {
        switch orientation {
        case .up: return 1
        case .down: return 3
        case .left: return 8
        case .right: return 6
        case .upMirrored: return 2
        case .downMirrored: return 4
        case .leftMirrored: return 5
        case .rightMirrored: return 7
        @unknown default: return 1
        }
    }
}
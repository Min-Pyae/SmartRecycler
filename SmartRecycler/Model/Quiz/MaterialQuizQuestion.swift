//
//  MaterialQuizQuestion.swift
//  SmartRecycler
//

import Foundation

struct MaterialQuizQuestion: Identifiable, Hashable {
    let id: String
    let level: Int
    let difficulty: String
    let prompt: String
    let options: [String]
    let correctIndex: Int
    /// Plastic, Paper, Metal, Glass, or General.
    let materialCategory: String
    let explanation: String
    let points: Int

    var correctAnswer: String {
        guard options.indices.contains(correctIndex) else { return "" }
        return options[correctIndex]
    }
}
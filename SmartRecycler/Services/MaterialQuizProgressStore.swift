//
//  MaterialQuizProgressStore.swift
//  SmartRecycler
//

import Foundation

struct MaterialQuizRoundResult {
    let quizLevel: Int
    let correctCount: Int
    let totalCount: Int
    let pointsEarned: Int
    let passedLevel: Bool
    let unlockedNextQuizLevel: Bool
}

struct MaterialQuizProgressSnapshot: Codable, Equatable {
    var totalEcoPoints: Int = 0
    var quizzesCompleted: Int = 0
    var highestUnlockedQuizLevel: Int = 1
    var bestCorrectByQuizLevel: [String: Int] = [:]

    func isQuizLevelUnlocked(_ level: Int) -> Bool {
        level >= 1 && level <= highestUnlockedQuizLevel
    }

    func bestScore(forQuizLevel level: Int) -> Int? {
        bestCorrectByQuizLevel[String(level)]
    }

    /// Passed the final level at least once (70%+ on that round).
    var hasCompletedAllQuizLevels: Bool {
        let finalLevel = MaterialQuizBank.levelCount
        guard highestUnlockedQuizLevel >= finalLevel else { return false }
        let bestOnFinal = bestCorrectByQuizLevel[String(finalLevel)] ?? 0
        return MaterialQuizScoring.didPass(
            correct: bestOnFinal,
            total: MaterialQuizBank.questionsPerLevel
        )
    }
}

enum MaterialQuizScoring {
    static func minimumCorrectToPass(questionCount: Int) -> Int {
        Int(ceil(Double(questionCount) * MaterialQuizBank.passThreshold))
    }

    static func didPass(correct: Int, total: Int) -> Bool {
        correct >= minimumCorrectToPass(questionCount: total)
    }
}

@MainActor
final class MaterialQuizProgressStore: ObservableObject {
    static let shared = MaterialQuizProgressStore()

    @Published private(set) var snapshot: MaterialQuizProgressSnapshot

    private let storageKey = "materialQuizProgress.v4"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(MaterialQuizProgressSnapshot.self, from: data) {
            snapshot = decoded
        } else if let migrated = Self.migrateLegacy(from: defaults) {
            snapshot = migrated
        } else {
            snapshot = MaterialQuizProgressSnapshot()
        }
    }

    func recordRound(
        quizLevel: Int,
        correctCount: Int,
        totalCount: Int,
        pointsEarned: Int
    ) -> MaterialQuizRoundResult {
        var updated = snapshot
        let passed = MaterialQuizScoring.didPass(correct: correctCount, total: totalCount)

        updated.totalEcoPoints += pointsEarned
        updated.quizzesCompleted += 1

        let levelKey = String(quizLevel)
        let priorBest = updated.bestCorrectByQuizLevel[levelKey, default: 0]
        updated.bestCorrectByQuizLevel[levelKey] = max(priorBest, correctCount)

        var unlockedNext = false
        if passed, quizLevel == updated.highestUnlockedQuizLevel, quizLevel < MaterialQuizBank.levelCount {
            updated.highestUnlockedQuizLevel = quizLevel + 1
            unlockedNext = true
        }

        snapshot = updated
        persist()

        return MaterialQuizRoundResult(
            quizLevel: quizLevel,
            correctCount: correctCount,
            totalCount: totalCount,
            pointsEarned: pointsEarned,
            passedLevel: passed,
            unlockedNextQuizLevel: unlockedNext
        )
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
    }

    private static func migrateLegacy(from defaults: UserDefaults) -> MaterialQuizProgressSnapshot? {
        struct StoredV3: Codable {
            var totalEcoPoints: Int = 0
            var quizzesCompleted: Int = 0
            var highestUnlockedQuizLevel: Int = 1
            var bestCorrectByQuizLevel: [String: Int] = [:]
        }

        if let data = defaults.data(forKey: "materialQuizProgress.v3"),
           let v3 = try? JSONDecoder().decode(StoredV3.self, from: data) {
            return MaterialQuizProgressSnapshot(
                totalEcoPoints: v3.totalEcoPoints,
                quizzesCompleted: v3.quizzesCompleted,
                highestUnlockedQuizLevel: v3.highestUnlockedQuizLevel,
                bestCorrectByQuizLevel: v3.bestCorrectByQuizLevel
            )
        }

        struct StoredV2: Codable {
            var totalEcoPoints: Int = 0
            var quizzesCompleted: Int = 0
            var highestUnlockedQuizLevel: Int = 1
            var bestCorrectByQuizLevel: [String: Int] = [:]
        }

        if let data = defaults.data(forKey: "materialQuizProgress.v2"),
           let v2 = try? JSONDecoder().decode(StoredV2.self, from: data) {
            return MaterialQuizProgressSnapshot(
                totalEcoPoints: v2.totalEcoPoints,
                quizzesCompleted: v2.quizzesCompleted,
                highestUnlockedQuizLevel: v2.highestUnlockedQuizLevel,
                bestCorrectByQuizLevel: v2.bestCorrectByQuizLevel
            )
        }

        struct StoredV1: Codable {
            var totalEcoPoints: Int = 0
            var quizzesCompleted: Int = 0
        }

        if let data = defaults.data(forKey: "materialQuizProgress.v1"),
           let v1 = try? JSONDecoder().decode(StoredV1.self, from: data) {
            return MaterialQuizProgressSnapshot(
                totalEcoPoints: v1.totalEcoPoints,
                quizzesCompleted: v1.quizzesCompleted
            )
        }

        return nil
    }
}
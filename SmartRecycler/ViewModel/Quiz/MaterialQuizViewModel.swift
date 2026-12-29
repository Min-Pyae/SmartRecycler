//
//  MaterialQuizViewModel.swift
//  SmartRecycler
//

import Foundation

@MainActor
final class MaterialQuizViewModel: ObservableObject {
    enum Phase {
        case ready
        case playing
        case finished(MaterialQuizRoundResult)
    }

    @Published private(set) var phase: Phase = .ready
    @Published var selectedQuizLevel: Int = 1
    @Published private(set) var activeQuizLevel: Int = 1
    @Published private(set) var questions: [MaterialQuizQuestion] = []
    @Published private(set) var currentIndex = 0
    @Published private(set) var sessionPoints = 0
    @Published var selectedOptionIndex: Int?
    @Published private(set) var showingFeedback = false
    @Published private(set) var lastAnswerWasCorrect = false

    private var correctQuestionIDs: Set<String> = []
    private let progressStore: MaterialQuizProgressStore

    init(progressStore: MaterialQuizProgressStore? = nil) {
        self.progressStore = progressStore ?? MaterialQuizProgressStore.shared
        syncSelectedLevelToProgress()
    }

    var currentQuestion: MaterialQuizQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var roundProgress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(questions.count)
    }

    func syncSelectedLevelToProgress() {
        selectedQuizLevel = min(
            progressStore.snapshot.highestUnlockedQuizLevel,
            MaterialQuizBank.levelCount
        )
    }

    func startRound(level: Int) {
        let nextQuestions = MaterialQuizBank.questions(forLevel: level)
        guard !nextQuestions.isEmpty else { return }
        activeQuizLevel = level
        questions = nextQuestions
        currentIndex = 0
        sessionPoints = 0
        correctQuestionIDs = []
        selectedOptionIndex = nil
        showingFeedback = false
        phase = .playing
    }

    func selectOption(_ index: Int) {
        guard !showingFeedback, let question = currentQuestion else { return }
        selectedOptionIndex = index
        let correct = index == question.correctIndex
        lastAnswerWasCorrect = correct
        showingFeedback = true

        if correct {
            sessionPoints += question.points
            correctQuestionIDs.insert(question.id)
        }
    }

    func advance() {
        guard showingFeedback else { return }
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            selectedOptionIndex = nil
            showingFeedback = false
        } else {
            let result = progressStore.recordRound(
                quizLevel: activeQuizLevel,
                correctCount: correctQuestionIDs.count,
                totalCount: questions.count,
                pointsEarned: sessionPoints
            )
            phase = .finished(result)
        }
    }

    func resetToReady() {
        phase = .ready
        questions = []
        currentIndex = 0
        selectedOptionIndex = nil
        showingFeedback = false
        syncSelectedLevelToProgress()
    }
}
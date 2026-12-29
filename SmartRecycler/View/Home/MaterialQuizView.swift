//
//  MaterialQuizView.swift
//  SmartRecycler
//

import SwiftUI

struct MaterialQuizHubCard: View {
    @ObservedObject var progressStore: MaterialQuizProgressStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Materials Quiz", systemImage: "brain.head.profile")
                        .font(.headline)
                        .foregroundStyle(AppTheme.primary)
                    Text("10 levels · 5 questions each · earn Eco Points")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                levelBadge
            }

            HStack(spacing: 12) {
                statPill(title: "Eco Points", value: "\(progressStore.snapshot.totalEcoPoints)", icon: "bolt.fill")
                statPill(title: "Level unlocked", value: "\(progressStore.snapshot.highestUnlockedQuizLevel)/\(MaterialQuizBank.levelCount)", icon: "lock.open.fill")
            }

            NavigationLink {
                MaterialQuizView()
            } label: {
                Text(hubQuizButtonTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding()
        .appCard()
    }

    private var hubQuizButtonTitle: String {
        let snapshot = progressStore.snapshot
        if snapshot.quizzesCompleted == 0 {
            return "Start quiz"
        }
        if snapshot.hasCompletedAllQuizLevels {
            return "Play again"
        }
        return "Continue quiz"
    }

    private var levelBadge: some View {
        Text("Level \(progressStore.snapshot.highestUnlockedQuizLevel)")
            .font(.caption.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(AppTheme.accent)
            .foregroundStyle(AppTheme.primaryDark)
            .clipShape(Capsule())
    }

    private func statPill(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .labelStyle(.titleAndIcon)
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(AppTheme.screenBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct MaterialQuizView: View {
    @StateObject private var viewModel = MaterialQuizViewModel()
    @ObservedObject private var progressStore = MaterialQuizProgressStore.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        Group {
            switch viewModel.phase {
            case .ready:
                quizIntro
            case .playing:
                quizPlaying
            case .finished(let result):
                quizResults(result)
            }
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Materials Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            viewModel.syncSelectedLevelToProgress()
        }
    }

    private var quizIntro: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("50-question recycling quiz")
                        .font(.title2.weight(.bold))
                    Text("Ten levels, five questions each. Score 4/5 to unlock the next level and earn Eco Points.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Choose a level", systemImage: "list.number")
                    LazyVGrid(columns: levelPickerColumns, spacing: 12) {
                        ForEach(1...MaterialQuizBank.levelCount, id: \.self) { level in
                            quizLevelTile(level)
                        }
                    }
                }
                .padding()
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Scoring", systemImage: "trophy.fill")
                    ruleRow("10 to 100 Eco Points per correct answer, depending on level")
                    ruleRow("Score 4/5 on a level to unlock the next one")
                }
                .padding()
                .appCard()
            }
            .padding()
            .padding(.bottom, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            quizIntroStartBar
        }
    }

    private var levelPickerColumns: [GridItem] {
        if horizontalSizeClass == .regular {
            return [GridItem(.adaptive(minimum: 180), spacing: 12)]
        }
        return [GridItem(.flexible())]
    }

    private var quizIntroStartBar: some View {
        let level = viewModel.selectedQuizLevel
        let points = MaterialQuizBank.points(forLevel: level)
        let unlocked = progressStore.snapshot.isQuizLevelUnlocked(level)

        return VStack(spacing: 8) {
            Text("Level \(level) · \(points) pts per correct answer")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Start") {
                viewModel.startRound(level: level)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!unlocked)
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background {
            AppTheme.screenBackground
                .shadow(color: .black.opacity(0.08), radius: 12, y: -4)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    @ViewBuilder
    private func quizLevelTile(_ level: Int) -> some View {
        let unlocked = progressStore.snapshot.isQuizLevelUnlocked(level)
        let selected = viewModel.selectedQuizLevel == level
        let best = progressStore.snapshot.bestScore(forQuizLevel: level)

        Button {
            guard unlocked else { return }
            viewModel.selectedQuizLevel = level
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Level \(level)")
                        .font(.subheadline.weight(.bold))
                    Spacer()
                    if unlocked {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selected ? AppTheme.primary : .secondary)
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                Text(MaterialQuizBank.difficultyTitle(for: level))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("\(MaterialQuizBank.points(forLevel: level)) pts · 5 Qs")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppTheme.primary)
                if let best {
                    Text("Best: \(best)/5")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.tierSelectionFill(colorScheme: colorScheme, selected: selected))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        selected ? AppTheme.primary.opacity(colorScheme == .dark ? 0.9 : 1) : Color.primary.opacity(colorScheme == .dark ? 0.08 : 0.06),
                        lineWidth: selected ? 2 : 1
                    )
            }
            .opacity(unlocked ? 1 : 0.5)
        }
        .buttonStyle(.plain)
    }

    private var quizPlaying: some View {
        VStack(spacing: 0) {
            if let question = viewModel.currentQuestion {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Level \(viewModel.activeQuizLevel) · Q\(viewModel.currentIndex + 1)/\(viewModel.questions.count)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(viewModel.sessionPoints) pts")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.primary)
                    }

                    ProgressView(value: viewModel.roundProgress)
                        .tint(AppTheme.primary)

                    Text(question.materialCategory.uppercased())
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.primaryDark)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.accent)
                        .clipShape(Capsule())

                    Text(question.prompt)
                        .font(.title3.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                            optionButton(option: option, index: index, question: question)
                        }

                        if viewModel.showingFeedback {
                            feedbackCard(for: question)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
        }
    }

    private func optionButton(option: String, index: Int, question: MaterialQuizQuestion) -> some View {
        let isSelected = viewModel.selectedOptionIndex == index
        let isCorrect = index == question.correctIndex
        let showState = viewModel.showingFeedback && (isSelected || isCorrect)

        return Button {
            viewModel.selectOption(index)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Text(optionLetter(index))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 22, alignment: .leading)
                Text(option)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)
                Spacer()
                if showState, isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.primary)
                } else if showState, isSelected {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(backgroundColor(showState: showState, isCorrect: isCorrect, isSelected: isSelected))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(borderColor(showState: showState, isCorrect: isCorrect, isSelected: isSelected), lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(viewModel.showingFeedback)
    }

    private func backgroundColor(showState: Bool, isCorrect: Bool, isSelected: Bool) -> Color {
        guard showState else { return AppTheme.cardBackground }
        if isCorrect { return AppTheme.accent }
        if isSelected { return Color.red.opacity(0.08) }
        return AppTheme.cardBackground
    }

    private func borderColor(showState: Bool, isCorrect: Bool, isSelected: Bool) -> Color {
        guard showState else { return .clear }
        if isCorrect { return AppTheme.primary }
        if isSelected { return .red.opacity(0.5) }
        return .clear
    }

    private func feedbackCard(for question: MaterialQuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(
                viewModel.lastAnswerWasCorrect ? "Nice!" : "Not quite",
                systemImage: viewModel.lastAnswerWasCorrect ? "hand.thumbsup.fill" : "lightbulb.fill"
            )
            .font(.headline)
            .foregroundStyle(viewModel.lastAnswerWasCorrect ? AppTheme.primary : .orange)

            if !viewModel.lastAnswerWasCorrect {
                Text("Correct: \(question.correctAnswer)")
                    .font(.subheadline.weight(.semibold))
            }

            Text(question.explanation)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button(viewModel.currentIndex + 1 < viewModel.questions.count ? "Next question" : "See results") {
                viewModel.advance()
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding()
        .appCard()
    }

    private func quizResults(_ result: MaterialQuizRoundResult) -> some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Text("Round complete")
                            .font(.title2.weight(.bold))
                        Text("\(result.correctCount) / \(result.totalCount) correct")
                            .font(.title3)
                            .foregroundStyle(AppTheme.primary)
                        Text("+\(result.pointsEarned) Eco Points")
                            .font(.headline)

                        if result.passedLevel {
                            resultLabel(
                                "Level \(result.quizLevel) passed",
                                systemImage: "checkmark.seal.fill",
                                emphasized: true
                            )
                        } else {
                            resultLabel(
                                "Score 4/5 to unlock the next level",
                                systemImage: "arrow.counterclockwise",
                                emphasized: false
                            )
                        }

                        if result.unlockedNextQuizLevel {
                            resultLabel(
                                "Level \(result.quizLevel + 1) unlocked!",
                                systemImage: "lock.open.fill",
                                emphasized: true
                            )
                        }
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .appCard()

                    VStack(spacing: 12) {
                        Button("Retry level \(result.quizLevel)") {
                            viewModel.startRound(level: result.quizLevel)
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        Button("Done") {
                            dismiss()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .center)
            }
        }
    }

    private func resultLabel(_ title: String, systemImage: String, emphasized: Bool) -> some View {
        Label {
            Text(title)
                .multilineTextAlignment(.center)
        } icon: {
            Image(systemName: systemImage)
        }
        .font(.subheadline.weight(emphasized ? .semibold : .regular))
        .foregroundStyle(emphasized ? AppTheme.primary : .secondary)
        .labelStyle(.titleAndIcon)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func optionLetter(_ index: Int) -> String {
        switch index {
        case 0: return "A"
        case 1: return "B"
        case 2: return "C"
        case 3: return "D"
        default: return "?"
        }
    }

    private func ruleRow(_ text: String) -> some View {
        Label {
            Text(text)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(AppTheme.primary)
        }
        .font(.subheadline)
        .labelStyle(.titleAndIcon)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

}
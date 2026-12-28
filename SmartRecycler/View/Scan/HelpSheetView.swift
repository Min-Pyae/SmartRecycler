//
//  HelpSheetView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct HelpSheetView: View {
    @Binding var show: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Label(
                        "We label your photo on device, then show material and recycling guidance plus Wikipedia, Recycle Now, WRAP, The Guardian, and YouTube where relevant. Most pages stay in the app. This is not a council bin-sorting service.",
                        systemImage: "sparkle.magnifyingglass"
                    )
                    .font(.body)
                    .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Accuracy", systemImage: "exclamationmark.triangle.fill")
                        ChecklistRow(text: ScanGuidanceCopy.householdReminder)
                        ChecklistRow(text: "Recognition uses a general photo model, not your council’s official sorter.")
                        ChecklistRow(text: "Use results as a starting point and follow your local bin rules.")
                    }
                    .padding()
                    .appCard()

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Tips", systemImage: "lightbulb.fill")
                        ChecklistRow(text: "Use one object per photo and center it in the frame.")
                        ChecklistRow(text: "Good lighting and a plain background help recognition.")
                        ChecklistRow(text: "Tap the result to open articles, videos, and disposal tips for that item.")
                    }
                    .padding()
                    .appCard()

                    Button("Got it") {
                        show = false
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("How it works")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    HelpSheetView(show: .constant(true))
}
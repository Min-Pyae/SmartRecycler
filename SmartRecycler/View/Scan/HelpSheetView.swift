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
                        "We label your photo on device to pick searches. Guides, news, and videos come from The Guardian and YouTube, not a bin-sorting model.",
                        systemImage: "sparkle.magnifyingglass"
                    )
                    .font(.body)
                    .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Accuracy", systemImage: "exclamationmark.triangle.fill")
                        ChecklistRow(text: "On-device recognition can mislabel mixed packaging, electronics, or odd angles.")
                        ChecklistRow(text: "Use results as a starting point. Follow your council’s bin rules.")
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
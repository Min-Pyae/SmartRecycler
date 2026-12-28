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
                        "Your photo is labeled on-device so we know what to search for. Recycling guides, news, and videos come from The Guardian and YouTube—not from a bin-sorting model.",
                        systemImage: "sparkle.magnifyingglass"
                    )
                    .font(.body)
                    .foregroundStyle(.secondary)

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
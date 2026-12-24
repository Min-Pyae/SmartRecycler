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
                        "The scanner uses on-device image classification to suggest a material type and show recycling tutorials.",
                        systemImage: "cpu"
                    )
                    .font(.body)
                    .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Tips", systemImage: "lightbulb.fill")
                        ChecklistRow(text: "Use one object per photo and center it in the frame.")
                        ChecklistRow(text: "Good lighting and a plain background improve accuracy.")
                        ChecklistRow(text: "Tap the result label to open disposal tips and DIY videos.")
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
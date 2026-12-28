//
//  AboutView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct AboutView: View {

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    aboutHeader

                    VStack(alignment: .leading, spacing: 16) {
                        SectionHeader("Features", systemImage: "star.fill")
                        FeatureText(text: "Scan household items to identify them and pull recycling guides from trusted sources")
                        FeatureText(text: "Take materials quizzes, earn Eco Points, and unlock harder levels")
                        FeatureText(text: "Read environment news and watch recycling videos matched to what you scanned")
                        FeatureText(text: "Read the latest news on the environment, recycling, and eco-friendly habits")
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard()

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader("Our mission", systemImage: "globe.americas.fill")
                        Text("Smart Recycler helps you sort everyday items with quick scans, clear guidance, and trusted resources.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard()
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("About")
        }
    }

    private var aboutHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Smart Recycler")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)

            Text("Scan · Learn · Recycle")
                .font(.headline)
                .foregroundStyle(taglineColor)

            Text("Your pocket guide to sorting household waste and making greener choices every day.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .fill(headerBackground)
        }
        .overlay {
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(AppTheme.primary.opacity(colorScheme == .dark ? 0.35 : 0.15), lineWidth: 1)
        }
    }

    private var taglineColor: Color {
        colorScheme == .dark
            ? Color(red: 0.52, green: 0.88, blue: 0.68)
            : AppTheme.primary
    }

    private var headerBackground: some ShapeStyle {
        if colorScheme == .dark {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [
                        AppTheme.primary.opacity(0.22),
                        AppTheme.cardBackground,
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        return AnyShapeStyle(
            LinearGradient(
                colors: [
                    AppTheme.accent.opacity(0.9),
                    AppTheme.cardBackground,
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

#Preview {
    AboutView()
}
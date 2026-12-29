//
//  MaterialDetailContent.swift
//  SmartRecycler
//

import SwiftUI

enum MaterialHeroStyle {
    /// Home material detail — centered material name.
    case home
    /// Scan result — leading “Category: …” under the artwork.
    case scanCategory
}

struct MaterialHeroView: View {
    let material: Material
    var style: MaterialHeroStyle = .home

    var body: some View {
        VStack(alignment: style == .scanCategory ? .leading : .center, spacing: 12) {
            Image(material.imageName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 200)
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [AppTheme.accent, AppTheme.cardBackground],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))

            Group {
                if style == .scanCategory {
                    Text("Category: \(material.name)")
                        .font(.headline)
                        .foregroundStyle(.primary)
                } else {
                    Text(material.name)
                        .font(.title)
                        .fontWeight(.bold)
                }
            }
            .frame(maxWidth: .infinity, alignment: style == .scanCategory ? .leading : .center)
        }
    }
}

struct MaterialDetailSections: View {
    let material: Material
    var showFoundIn: Bool = true
    var showRecyclingTips: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if showFoundIn {
                detailCard(title: "Common sources", icon: "house.fill") {
                    ForEach(Array(material.foundIn.enumerated()), id: \.offset) { _, item in
                        ChecklistRow(text: item)
                    }
                }
            }

            detailCard(title: "Disposal", icon: "trash.fill") {
                ForEach(Array(material.disposal.enumerated()), id: \.offset) { _, item in
                    Text(item)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            if showRecyclingTips {
                detailCard(title: "Recycling tips", icon: "leaf.fill") {
                    ForEach(Array(material.tips.enumerated()), id: \.offset) { _, item in
                        Text(item)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func detailCard(title: String, icon: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title, systemImage: icon)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }
}

struct ChecklistRow: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(.subheadline)
            .tint(AppTheme.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
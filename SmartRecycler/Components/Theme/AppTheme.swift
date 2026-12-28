//
//  AppTheme.swift
//  SmartRecycler
//

import SwiftUI

enum AppTheme {
    static let primary = Color(red: 0.18, green: 0.65, blue: 0.42)
    static let primaryDark = Color(red: 0.12, green: 0.48, blue: 0.32)
    static let accent = Color(red: 0.85, green: 0.94, blue: 0.88)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let nestedCardBackground = Color(.tertiarySystemGroupedBackground)
    static let screenBackground = Color(.systemGroupedBackground)

    static func tierSelectionFill(colorScheme: ColorScheme, selected: Bool) -> Color {
        if selected {
            return colorScheme == .dark ? primary.opacity(0.28) : accent
        }
        return nestedCardBackground
    }

    static let cardCornerRadius: CGFloat = 16
    static let cardShadowRadius: CGFloat = 8
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppTheme.primary.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(AppTheme.primaryDark)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(AppTheme.cardBackground.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(AppTheme.primary.opacity(0.45), lineWidth: 1.5)
            }
    }
}

struct AppCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: AppTheme.cardShadowRadius, y: 4)
    }
}

extension View {
    func appCard() -> some View {
        modifier(AppCardModifier())
    }
}

struct SectionHeader: View {
    let title: String
    let systemImage: String?

    init(_ title: String, systemImage: String? = nil) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: 8) {
            if let systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(AppTheme.primary)
            }
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
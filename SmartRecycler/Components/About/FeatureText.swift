//
//  FeatureText.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct FeatureText: View {

    let text: String

    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(.subheadline)
            .tint(AppTheme.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    FeatureText(text: "Example feature with enough text to wrap onto a second line.")
        .padding()
}
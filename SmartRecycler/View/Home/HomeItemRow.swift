//
//  HomeItemRow.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct HomeItemRow: View {
    var material: Material

    var body: some View {
        VStack(spacing: 12) {
            Image(material.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 72)
                .padding(.top, 8)

            Text(material.name)
                .font(.headline)
                .foregroundStyle(.primary)

            Text("Tap to learn more")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .appCard()
    }
}
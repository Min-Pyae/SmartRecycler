//
//  HomeDetailiew.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct HomeDetailView: View {

    var material: Material

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                MaterialHeroView(material: material)
                MaterialDetailSections(material: material)
            }
            .padding()
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(material.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    NavigationStack {
        HomeDetailView(material: Material(
            name: "Plastic",
            imageName: "Plastic",
            foundIn: ["Food packaging, including bottles and containers."],
            disposal: ["Remove non-recyclable parts like caps when required locally."],
            tips: ["Clean and dry containers before recycling."]
        ))
    }
}
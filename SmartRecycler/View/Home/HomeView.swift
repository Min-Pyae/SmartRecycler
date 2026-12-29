//
//  HomeView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 28/04/2024.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var viewModel = HomeViewModel()
    @ObservedObject private var quizProgress = MaterialQuizProgressStore.shared

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    homeHeader

                    MaterialQuizHubCard(progressStore: quizProgress)

                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(viewModel.materials) { material in
                            NavigationLink(value: material) {
                                HomeItemRow(material: material)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Materials")
            .navigationDestination(for: Material.self) { material in
                HomeDetailView(material: material)
            }
        }
    }

    private var homeHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recycle smarter")
                .font(.title2)
                .fontWeight(.bold)
            Text("Explore common materials and learn how to dispose of them responsibly.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .appCard()
    }
}

#Preview {
    HomeView()
}
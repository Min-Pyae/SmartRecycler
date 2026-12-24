//
//  ContentView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 01/04/2024.
//

import SwiftUI

struct ContentView: View {

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "leaf.fill")
                }

            ArticlesView()
                .tabItem {
                    Label("Articles", systemImage: "newspaper.fill")
                }

            CameraView(classifier: ImageClassifier())
                .tabItem {
                    Label("Scan", systemImage: "viewfinder")
                }

            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SettingsViewModel())
}
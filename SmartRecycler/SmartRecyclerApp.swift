//
//  RecycleSmartGuideApp.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 01/04/2024.
//

import SwiftUI

@main
struct SmartRecyclerApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settingsViewModel)
                .tint(AppTheme.primary)
                .onAppear {
                    settingsViewModel.applySavedAppearance()
                }
        }
    }
}
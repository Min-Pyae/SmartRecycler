//
//  SettingsView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct SettingsView: View {

    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $viewModel.isDarkMode) {
                        Label("Dark mode", systemImage: "moon.fill")
                    }
                } header: {
                    Text("Appearance")
                }

                Section {
                    Toggle(isOn: $viewModel.isNotificationsEnabled) {
                        Label("Notifications", systemImage: "bell.fill")
                    }
                } header: {
                    Text("General")
                }

                Section {
                    Toggle(isOn: $viewModel.isLocationTrackingEnabled) {
                        Label("Location", systemImage: "location.fill")
                    }
                } header: {
                    Text("Privacy")
                }

                Section {
                    LabeledContent {
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
        }
        .onAppear {
            if UserDefaults.standard.object(forKey: "isDarkMode") == nil {
                viewModel.isDarkMode = (colorScheme == .dark)
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
//
//  SettingsView.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI

struct SettingsView: View {

    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(selection: $viewModel.appearance) {
                        ForEach(AppearanceOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    } label: {
                        Label("Appearance", systemImage: "circle.lefthalf.filled")
                    }
                } footer: {
                    Text("Choose light, dark, or match your iPhone’s system setting.")
                }

                Section {
                    Toggle(isOn: notificationsBinding) {
                        Label("Reminders", systemImage: "bell.fill")
                    }

                    if viewModel.notificationStatusText.contains("Denied") {
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        } label: {
                            Text("Open System Settings")
                        }
                    }
                } footer: {
                    Text("Allow notifications if you add recycling reminders later.")
                }

                Section {
                    Toggle(isOn: $viewModel.hapticsEnabled) {
                        Label("Haptic Feedback", systemImage: "hand.tap.fill")
                    }
                } footer: {
                    Text("A short vibration when an item is recognized.")
                }

                Section {
                    LabeledContent("Version") {
                        Text(AppInfo.marketingVersion)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .tint(AppTheme.primary)
        }
        .onAppear {
            viewModel.applySavedAppearance()
        }
        .task {
            await viewModel.refreshNotificationStatus()
        }
        .onChange(of: viewModel.appearance) { _, _ in
            viewModel.applySavedAppearance()
        }
    }

    private var notificationsBinding: Binding<Bool> {
        Binding(
            get: { viewModel.notificationsOn },
            set: { newValue in
                Task { await viewModel.setNotifications(enabled: newValue) }
            }
        )
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
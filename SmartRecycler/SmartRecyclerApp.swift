//
//  RecycleSmartGuideApp.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 01/04/2024.
//

import SwiftUI

private enum LaunchScreenMetrics {
    static let logoSize: CGFloat = 320
    static let titleLogoSpacing: CGFloat = 16
    static let minimumVisibleDuration: TimeInterval = 2.5
}

private final class LaunchClock {
    static let shared = LaunchClock()
    let startedAt = Date()
    private init() {}
}

@main
struct SmartRecyclerApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel()

    init() {
        _ = LaunchClock.shared
        Task.detached(priority: .utility) {
            Classifier.warmup()
        }
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(settingsViewModel)
                .tint(AppTheme.primary)
                .preferredColorScheme(settingsViewModel.preferredColorScheme)
        }
    }
}

private struct AppRootView: View {
    @EnvironmentObject private var settingsViewModel: SettingsViewModel

    @State private var showLaunchSplash = true

    var body: some View {
        ZStack {
            ContentView()
                .onAppear {
                    settingsViewModel.applySavedAppearance()
                }

            if showLaunchSplash {
                LaunchSplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            await dismissSplashWhenReady()
        }
    }

    @MainActor
    private func dismissSplashWhenReady() async {
        let elapsed = Date().timeIntervalSince(LaunchClock.shared.startedAt)
        let remaining = max(0, LaunchScreenMetrics.minimumVisibleDuration - elapsed)
        if remaining > 0 {
            try? await Task.sleep(for: .seconds(remaining))
        }
        withAnimation(.easeOut(duration: 0.45)) {
            showLaunchSplash = false
        }
    }
}

/// Matches `Launch Screen.storyboard` so the handoff from the system launch screen feels seamless.
private struct LaunchSplashView: View {
    var body: some View {
        Color.white
            .ignoresSafeArea()
            .overlay {
                VStack(spacing: LaunchScreenMetrics.titleLogoSpacing) {
                    Image("SmartRecyclerLogo")
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: LaunchScreenMetrics.logoSize, height: LaunchScreenMetrics.logoSize)

                    Text("Smart Recycler")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                }
                .offset(y: -20)
            }
    }
}
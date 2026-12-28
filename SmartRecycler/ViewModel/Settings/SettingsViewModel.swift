//
//  SettingsViewModel.swift
//  RecycleSmartGuide
//
//  Created by Chris Min on 29/04/2024.
//

import SwiftUI
import UserNotifications

enum AppearanceOption: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@MainActor
class SettingsViewModel: ObservableObject {

    @Published var appearance: AppearanceOption {
        didSet {
            UserDefaults.standard.set(appearance.rawValue, forKey: Self.appearanceKey)
            legacySyncDarkModeFlag()
        }
    }

    @Published private(set) var notificationsOn: Bool = false
    @Published private(set) var notificationStatusText: String = "Off"
    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Self.hapticsKey) }
    }

    private static let appearanceKey = "appearanceOption"
    private static let hapticsKey = "hapticsEnabled"
    private static let darkModeKey = "isDarkMode"

    var preferredColorScheme: ColorScheme? {
        appearance.colorScheme
    }

    init() {
        if let stored = UserDefaults.standard.string(forKey: Self.appearanceKey),
           let option = AppearanceOption(rawValue: stored) {
            appearance = option
        } else if UserDefaults.standard.object(forKey: Self.darkModeKey) != nil {
            appearance = UserDefaults.standard.bool(forKey: Self.darkModeKey) ? .dark : .light
        } else {
            appearance = .system
        }

        hapticsEnabled = UserDefaults.standard.object(forKey: Self.hapticsKey) as? Bool ?? true
        legacySyncDarkModeFlag()
    }

    func refreshNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            notificationsOn = true
            notificationStatusText = "Allowed"
        case .denied:
            notificationsOn = false
            notificationStatusText = "Denied in Settings"
        case .notDetermined:
            notificationsOn = false
            notificationStatusText = "Not enabled"
        @unknown default:
            notificationsOn = false
            notificationStatusText = "Unknown"
        }
    }

    func setNotifications(enabled: Bool) async {
        let center = UNUserNotificationCenter.current()

        if enabled {
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
                notificationsOn = granted
                notificationStatusText = granted ? "Allowed" : "Not allowed"
            } catch {
                notificationsOn = false
                notificationStatusText = "Could not enable"
            }
        } else {
            notificationsOn = false
            notificationStatusText = "Off"
            center.removeAllPendingNotificationRequests()
            center.removeAllDeliveredNotifications()
        }
    }

    func applySavedAppearance() {
        legacySyncDarkModeFlag()
        guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene else { return }
        let style: UIUserInterfaceStyle = {
            switch appearance {
            case .system: return .unspecified
            case .light: return .light
            case .dark: return .dark
            }
        }()
        windowScene.windows.forEach { $0.overrideUserInterfaceStyle = style }
    }

    func triggerSuccessHaptic() {
        guard hapticsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }

    private func legacySyncDarkModeFlag() {
        switch appearance {
        case .dark:
            UserDefaults.standard.set(true, forKey: Self.darkModeKey)
        case .light:
            UserDefaults.standard.set(false, forKey: Self.darkModeKey)
        case .system:
            break
        }
    }
}

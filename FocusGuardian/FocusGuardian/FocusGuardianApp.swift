import SwiftUI

@main
struct FocusGuardianApp: App {
    @StateObject private var focusStore = FocusStore()
    @StateObject private var audioEngine = AudioEngine()
    private let windowManager = WindowManager()
    private let notificationManager = NotificationManager()

    var body: some Scene {
        MenuBarExtra("FocusGuardian", systemImage: focusStore.currentSession != nil ? "brain.head.profile.fill" : "brain.head.profile") {
            MenuBarView(
                focusStore: focusStore,
                audioEngine: audioEngine,
                windowManager: windowManager,
                notificationManager: notificationManager
            )
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
        }
    }

    init() {
        requestNotificationPermission()
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
}

import UserNotifications

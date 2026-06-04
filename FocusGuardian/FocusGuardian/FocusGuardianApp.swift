import SwiftUI

@main
struct FocusGuardianApp: App {
    @StateObject private var focusStore = FocusStore()
    @StateObject private var audioEngine = AudioEngine()
    @StateObject private var notificationManager = NotificationManager()
    private let windowManager = WindowManager()

    var body: some Scene {
        MenuBarExtra("FocusGuardian", systemImage: focusStore.currentSession != nil ? "brain.head.profile.fill" : "brain.head.profile") {
            MenuBarView(
                focusStore: focusStore,
                audioEngine: audioEngine,
                notificationManager: notificationManager,
                windowManager: windowManager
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

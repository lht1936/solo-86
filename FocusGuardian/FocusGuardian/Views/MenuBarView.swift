import SwiftUI

struct MenuBarView: View {
    @ObservedObject var focusStore: FocusStore
    @ObservedObject var audioEngine: AudioEngine
    @ObservedObject var notificationManager: NotificationManager
    let windowManager: WindowManager

    @State private var selectedTab: Tab = .focus

    private enum Tab {
        case focus, history
    }

    private var isSessionActive: Bool {
        focusStore.currentSession != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            if isSessionActive {
                ActiveSessionView(
                    focusStore: focusStore,
                    audioEngine: audioEngine,
                    onStop: stopFocus
                )
            } else {
                tabContent
            }
        }
        .frame(width: 320)
    }

    @ViewBuilder
    private var tabContent: some View {
        HStack(spacing: 0) {
            TabButton(title: "专注", icon: "brain.head.profile", isSelected: selectedTab == .focus) {
                selectedTab = .focus
            }
            TabButton(title: "记录", icon: "clock.arrow.circlepath", isSelected: selectedTab == .history) {
                selectedTab = .history
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)

        Divider()

        Group {
            switch selectedTab {
            case .focus:
                ModeSelectionView(
                    focusStore: focusStore,
                    audioEngine: audioEngine,
                    notificationManager: notificationManager,
                    onStart: startFocus
                )
            case .history:
                HistoryView(focusStore: focusStore)
            }
        }
    }

    private func startFocus(_ mode: FocusMode) {
        focusStore.startSession(mode: mode)

        windowManager.hideDistractingWindows(keepBundleIdentifiers: mode.suggestedAppsToKeep)
        notificationManager.enableDoNotDisturb()
        audioEngine.start(noiseType: mode.noiseType)
    }

    private func stopFocus() {
        audioEngine.stop()
        windowManager.restoreAllWindows()
        notificationManager.disableDoNotDisturb()

        if let session = focusStore.endCurrentSession() {
            showCompletionNotification(session: session)
        }
    }

    private func showCompletionNotification(session: FocusSession) {
        let content = UNMutableNotificationContent()
        content.title = "专注完成！"
        content.subtitle = "\(session.mode.displayName)模式 · \(session.formattedDuration)"
        content.body = "做得好，继续保持专注 💪"
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}

import UserNotifications

struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .foregroundColor(isSelected ? .accentColor : .secondary)
    }
}

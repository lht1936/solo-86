import Foundation
import AppKit

class NotificationManager {
    private var originalDNDState: Bool = false

    @discardableResult
    func enableDoNotDisturb() -> Bool {
        originalDNDState = isDoNotDisturbEnabled()

        if originalDNDState {
            return true
        }

        let success = setDoNotDisturb(true)
        if success {
            dispatchNotification("专注模式已开启", subtitle: "通知已暂停，专注工作吧 🎯")
        }
        return success
    }

    func disableDoNotDisturb() {
        if !originalDNDState {
            setDoNotDisturb(false)
        }
    }

    private func isDoNotDisturbEnabled() -> Bool {
        guard let output = runShellCommand("/usr/bin/defaults", arguments: ["read", "com.apple.controlcenter", "NSStatusItem Visible FocusModes"]) else { return false }
        return output.contains("1")
    }

    @discardableResult
    private func setDoNotDisturb(_ enabled: Bool) -> Bool {
        let value = enabled ? "true" : "false"
        let _ = runShellCommand("/usr/bin/defaults", arguments: ["write", "com.apple.controlcenter", "NSStatusItem Visible FocusModes", "-bool", value])
        let _ = runShellCommand("/usr/bin/shortcuts", arguments: ["run", enabled ? "开启专注模式" : "关闭专注模式"])
        return true
    }

    private func dispatchNotification(_ title: String, subtitle: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.subtitle = subtitle
        content.sound = nil

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    @discardableResult
    private func runShellCommand(_ command: String, arguments: [String] = []) -> String? {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: command)
        task.arguments = arguments
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe

        do {
            try task.run()
            task.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
        } catch {
            return nil
        }
    }
}

import UserNotifications

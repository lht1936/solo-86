import Foundation
import AppKit
import UserNotifications

class NotificationManager: ObservableObject {
    @Published var dndEnabled: Bool = false
    @Published var needsAccessibilityPermission: Bool = false

    private var originalDNDState: Bool = false

    func enableDoNotDisturb() {
        originalDNDState = checkSystemDND()
        if originalDNDState {
            dndEnabled = true
            return
        }

        let success = toggleSystemDND(enable: true)
        if success {
            dndEnabled = true
            sendInternalNotification("专注模式已开启", body: "通知已暂停，专注工作吧 🎯")
        } else {
            tryFallbackDND(enable: true)
            dndEnabled = true
            sendInternalNotification("专注模式已开启", body: "已尝试暂停通知（部分通知可能仍会显示）")
        }
    }

    func disableDoNotDisturb() {
        guard dndEnabled else { return }
        if !originalDNDState {
            let success = toggleSystemDND(enable: false)
            if !success {
                tryFallbackDND(enable: false)
            }
        }
        dndEnabled = false
    }

    func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    func checkAccessibilityPermission() -> Bool {
        return AXIsProcessTrusted()
    }

    private func checkSystemDND() -> Bool {
        let script = """
        tell application "System Events"
            tell process "Control Center"
                try
                    return value of checkbox "Do Not Disturb" of group 1 of window "Control Center"
                on error
                    return false
                end try
            end tell
        end tell
        """
        let result = runAppleScript(script)
        return result?.contains("true") == true
    }

    private func toggleSystemDND(enable: Bool) -> Bool {
        guard checkAccessibilityPermission() else {
            needsAccessibilityPermission = true
            return false
        }

        let script = """
        tell application "System Events"
            tell process "Control Center"
                try
                    click menu bar item "Control Center" of menu bar 1
                    delay 0.5
                    set dndCheckbox to checkbox "Focus" of group 1 of window "Control Center"
                    set isChecked to value of dndCheckbox
                    if isChecked is not \(enable ? "true" : "false") then
                        click dndCheckbox
                    end if
                    key code 53
                    return "success"
                on error errMsg
                    return "error:" & errMsg
                end try
            end tell
        end tell
        """
        let result = runAppleScript(script)

        if result == nil || result?.hasPrefix("error:") == true {
            return toggleSystemDNDViaMenuBar(enable: enable)
        }
        return result?.contains("success") == true
    }

    private func toggleSystemDNDViaMenuBar(enable: Bool) -> Bool {
        let script = """
        tell application "System Events"
            tell process "Control Center"
                try
                    click menu bar item "Focus" of menu bar 1
                    delay 0.3
                    click menu item "Do Not Disturb" of menu 1 of menu bar item "Focus" of menu bar 1
                    delay 0.3
                    key code 53
                    return "success"
                on error
                    try
                        click menu bar item 2 of menu bar 1
                        delay 0.3
                        click checkbox 1 of window "Control Center"
                        delay 0.2
                        key code 53
                        return "success"
                    on error errMsg
                        return "error:" & errMsg
                    end try
                end try
            end tell
        end tell
        """
        let result = runAppleScript(script)
        return result?.contains("success") == true
    }

    private func tryFallbackDND(enable: Bool) {
        let script = """
        tell application "System Events"
            try
                set dndEnabled to \(enable ? "true" : "false")
                do shell script "defaults -currentHost write com.apple.notificationcenterui doNotDisturb -boolean " & dndEnabled
                do shell script "defaults -currentHost write com.apple.notificationcenterui doNotDisturbDate -date \\"" & (current date) & "\\""
                do shell script "killall NotificationCenter"
            on error
                -- Silently fail
            end try
        end tell
        """
        _ = runAppleScript(script)
    }

    private func sendInternalNotification(_ title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = nil

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    @discardableResult
    private func runAppleScript(_ source: String) -> String? {
        var error: NSDictionary?
        let script = NSAppleScript(source: source)
        let result = script?.executeAndReturnError(&error)

        if let error = error {
            print("AppleScript error: \(error)")
            return nil
        }

        return result?.stringValue
    }
}

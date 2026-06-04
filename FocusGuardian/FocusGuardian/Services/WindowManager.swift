import Cocoa
import AppKit

class WindowManager {
    private var hiddenApps: [NSRunningApplication] = []

    func hideDistractingWindows(keepBundleIdentifiers: [String]) {
        var keepSet = Set(keepBundleIdentifiers)
        keepSet.insert(Bundle.main.bundleIdentifier ?? "")

        let systemApps: Set<String> = [
            "com.apple.dock",
            "com.apple.finder",
            "com.apple.systempreferences",
            "com.apple.ActivityMonitor",
            "com.apple.keychainaccess"
        ]

        for app in NSWorkspace.shared.runningApplications {
            guard app.activationPolicy == .regular else { continue }
            guard let bundleID = app.bundleIdentifier else { continue }
            guard !keepSet.contains(bundleID) else { continue }
            guard !systemApps.contains(bundleID) else { continue }

            if app.hide() {
                hiddenApps.append(app)
            }
        }
    }

    func restoreAllWindows() {
        for app in hiddenApps {
            app.unhide()
        }
        hiddenApps.removeAll()
    }
}

import Foundation

enum FocusMode: String, CaseIterable, Codable, Identifiable {
    case writing = "writing"
    case development = "development"
    case meeting = "meeting"
    case reading = "reading"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .writing: return "写作"
        case .development: return "开发"
        case .meeting: return "会议"
        case .reading: return "阅读"
        }
    }

    var icon: String {
        switch self {
        case .writing: return "pencil.line"
        case .development: return "chevron.left.forwardslash.chevron.right"
        case .meeting: return "person.2.wave.2"
        case .reading: return "book"
        }
    }

    var noiseType: NoiseType {
        switch self {
        case .writing: return .brown
        case .development: return .white
        case .meeting: return .pink
        case .reading: return .brown
        }
    }

    var defaultDurationMinutes: Int {
        switch self {
        case .writing: return 45
        case .development: return 60
        case .meeting: return 30
        case .reading: return 40
        }
    }

    var suggestedAppsToKeep: [String] {
        switch self {
        case .writing:
            return ["com.apple.iWork.Pages", "com.apple.Notes", "com.brettterpstra.marked2", "com.macromates.TextMate.preview"]
        case .development:
            return ["com.apple.dt.Xcode", "com.microsoft.VSCode", "com.googlecode.iterm2", "com.apple.Terminal", "com.github.wez.wezterm"]
        case .meeting:
            return ["com.microsoft.teams", "us.zoom.xos", "com.apple.FaceTime", "com.google.Chrome", "com.apple.Safari"]
        case .reading:
            return ["com.apple.iBooks", "com.apple.Safari", "com.reederapp.5.macOS", "com.apple.Notes"]
        }
    }
}

enum NoiseType: String, CaseIterable, Codable, Identifiable {
    case white = "white"
    case pink = "pink"
    case brown = "brown"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .white: return "白噪音"
        case .pink: return "粉噪音"
        case .brown: return "棕噪音"
        }
    }

    var icon: String {
        switch self {
        case .white: return "wave.3.forward"
        case .pink: return "wave.3.right"
        case .brown: return "wave.3.backward"
        }
    }
}

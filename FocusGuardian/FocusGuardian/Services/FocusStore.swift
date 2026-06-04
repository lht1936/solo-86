import Foundation
import Combine

class FocusStore: ObservableObject {
    @Published var sessions: [FocusSession] = []
    @Published var currentSession: FocusSession?

    private let saveKey = "focus_sessions"
    private let defaults = UserDefaults.standard

    init() {
        loadSessions()
    }

    func startSession(mode: FocusMode) {
        let session = FocusSession(mode: mode)
        currentSession = session
        saveCurrentSession()
    }

    func endCurrentSession() -> FocusSession? {
        guard var session = currentSession else { return nil }
        session.end()
        sessions.append(session)
        currentSession = nil
        saveSessions()
        clearCurrentSession()
        return session
    }

    func cancelCurrentSession() {
        currentSession = nil
        clearCurrentSession()
    }

    var todayTotalDuration: TimeInterval {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return sessions
            .filter { calendar.isDate($0.startTime, inSameDayAs: today) }
            .reduce(0) { $0 + ($1.duration ?? 0) }
    }

    var weekTotalDuration: TimeInterval {
        let calendar = Calendar.current
        let now = Date()
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else { return 0 }
        return sessions
            .filter { $0.startTime >= weekAgo }
            .reduce(0) { $0 + ($1.duration ?? 0) }
    }

    var totalSessions: Int {
        sessions.count
    }

    func sessionsForMode(_ mode: FocusMode) -> [FocusSession] {
        sessions.filter { $0.mode == mode }
    }

    func averageDurationForMode(_ mode: FocusMode) -> TimeInterval {
        let modeSessions = sessionsForMode(mode).compactMap { $0.duration }
        guard !modeSessions.isEmpty else { return 0 }
        return modeSessions.reduce(0, +) / Double(modeSessions.count)
    }

    func formattedDuration(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        }
        return "\(minutes)分钟"
    }

    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            defaults.set(encoded, forKey: saveKey)
        }
    }

    private func saveCurrentSession() {
        if let session = currentSession,
           let encoded = try? JSONEncoder().encode(session) {
            defaults.set(encoded, forKey: "current_session")
        }
    }

    private func clearCurrentSession() {
        defaults.removeObject(forKey: "current_session")
    }

    private func loadSessions() {
        if let data = defaults.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) {
            sessions = decoded
        }

        if let data = defaults.data(forKey: "current_session"),
           let decoded = try? JSONDecoder().decode(FocusSession.self, from: data) {
            currentSession = decoded
        }
    }
}

import Foundation

struct FocusSession: Codable, Identifiable {
    let id: UUID
    let mode: FocusMode
    let startTime: Date
    var endTime: Date?
    var duration: TimeInterval?

    var isActive: Bool { endTime == nil }

    var formattedDuration: String {
        let interval = duration ?? (endTime != nil ? endTime!.timeIntervalSince(startTime) : 0)
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        if minutes >= 60 {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            return String(format: "%dh %dm", hours, remainingMinutes)
        }
        return String(format: "%d分%d秒", minutes, seconds)
    }

    init(mode: FocusMode) {
        self.id = UUID()
        self.mode = mode
        self.startTime = Date()
        self.endTime = nil
        self.duration = nil
    }

    mutating func end() {
        endTime = Date()
        duration = endTime!.timeIntervalSince(startTime)
    }
}

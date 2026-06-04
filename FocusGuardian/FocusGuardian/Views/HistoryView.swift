import SwiftUI

struct HistoryView: View {
    @ObservedObject var focusStore: FocusStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("专注统计")
                .font(.headline)

            HStack(spacing: 16) {
                StatCard(title: "今日", value: focusStore.formattedDuration(focusStore.todayTotalDuration), icon: "sun.max")
                StatCard(title: "本周", value: focusStore.formattedDuration(focusStore.weekTotalDuration), icon: "calendar")
                StatCard(title: "总计", value: "\(focusStore.totalSessions)次", icon: "flame")
            }

            Divider()

            if focusStore.sessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("还没有专注记录")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                Text("最近记录")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(Array(focusStore.sessions.suffix(10).reversed())) { session in
                            SessionRow(session: session)
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
        }
        .padding()
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.accentColor)
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct SessionRow: View {
    let session: FocusSession

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: session.startTime)
    }

    var body: some View {
        HStack {
            Image(systemName: session.mode.icon)
                .font(.caption)
                .foregroundColor(.accentColor)
                .frame(width: 20)

            Text(session.mode.displayName)
                .font(.caption)

            Spacer()

            Text(timeString)
                .font(.caption2)
                .foregroundColor(.secondary)

            Text(session.formattedDuration)
                .font(.caption)
                .fontWeight(.medium)
                .monospacedDigit()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

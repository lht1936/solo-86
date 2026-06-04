import SwiftUI

struct ModeSelectionView: View {
    @ObservedObject var focusStore: FocusStore
    @ObservedObject var audioEngine: AudioEngine
    @ObservedObject var notificationManager: NotificationManager
    let onStart: (FocusMode) -> Void

    @State private var selectedMode: FocusMode = .writing
    @State private var hideWindows: Bool = true
    @State private var enableDND: Bool = true
    @State private var playNoise: Bool = true

    private let modes = FocusMode.allCases

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选择专注模式")
                .font(.headline)
                .padding(.bottom, 2)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(modes) { mode in
                    ModeCard(mode: mode, isSelected: selectedMode == mode)
                        .onTapGesture {
                            selectedMode = mode
                        }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("专注选项")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Toggle(isOn: $hideWindows) {
                    Label("隐藏干扰窗口", systemImage: "eye.slash")
                }
                .toggleStyle(.checkbox)

                Toggle(isOn: $enableDND) {
                    Label("暂停通知", systemImage: "bell.slash")
                }
                .toggleStyle(.checkbox)

                if enableDND && notificationManager.needsAccessibilityPermission {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("需要辅助功能权限才能暂停通知")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Button("授权") {
                            notificationManager.requestAccessibilityPermission()
                        }
                        .font(.caption2)
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                    .padding(.leading, 24)
                }

                Toggle(isOn: $playNoise) {
                    Label("播放\(selectedMode.noiseType.displayName)", systemImage: "speaker.wave.2")
                }
                .toggleStyle(.checkbox)
            }

            Button(action: {
                onStart(selectedMode)
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("开始专注")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }
}

struct ModeCard: View {
    let mode: FocusMode
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: mode.icon)
                .font(.title2)
                .foregroundColor(isSelected ? .white : .accentColor)

            Text(mode.displayName)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(isSelected ? Color.accentColor : Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color.accentColor : Color(nsColor: .separatorColor), lineWidth: isSelected ? 2 : 1)
        )
    }
}

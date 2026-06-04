import SwiftUI

struct ActiveSessionView: View {
    @ObservedObject var focusStore: FocusStore
    @ObservedObject var audioEngine: AudioEngine
    let onStop: () -> Void

    @State private var elapsed: TimeInterval = 0
    @State private var timer: Timer?

    private var currentMode: FocusMode? {
        focusStore.currentSession?.mode
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                if let mode = currentMode {
                    Image(systemName: mode.icon)
                        .font(.title3)
                        .foregroundColor(.accentColor)
                    Text(mode.displayName)
                        .font(.headline)
                }
                Spacer()
                Circle()
                    .fill(Color.green)
                    .frame(width: 8, height: 8)
                    .overlay(
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                            .opacity(0.5)
                            .scaleEffect(isActiveAnimation ? 1.8 : 1.0)
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isActiveAnimation)
                    )
            }

            Text(formatElapsed(elapsed))
                .font(.system(size: 48, weight: .thin, design: .monospaced))
                .monospacedDigit()

            VStack(spacing: 8) {
                HStack {
                    Label(audioEngine.isPlaying ? audioEngine.noiseType.displayName : "已静音",
                          systemImage: audioEngine.isPlaying ? "speaker.wave.2" : "speaker.slash")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }

                if audioEngine.isPlaying {
                    HStack {
                        Text("音量")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Slider(value: Binding(
                            get: { audioEngine.volume },
                            set: { audioEngine.setVolume($0) }
                        ), in: 0...1)
                        .controlSize(.small)
                    }
                }
            }

            HStack(spacing: 12) {
                Button(action: {
                    if audioEngine.isPlaying {
                        audioEngine.stop()
                    } else if let mode = currentMode {
                        audioEngine.start(noiseType: mode.noiseType)
                    }
                }) {
                    Image(systemName: audioEngine.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Button(action: onStop) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("结束专注")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .controlSize(.regular)
            }
        }
        .padding()
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }

    @State private var isActiveAnimation = true

    private func startTimer() {
        if let session = focusStore.currentSession {
            elapsed = Date().timeIntervalSince(session.startTime)
        }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if let session = focusStore.currentSession {
                elapsed = Date().timeIntervalSince(session.startTime)
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func formatElapsed(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        let seconds = Int(interval) % 60
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

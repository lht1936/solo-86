import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
            AboutView()
                .tabItem {
                    Label("关于", systemImage: "info.circle")
                }
        }
        .frame(width: 400, height: 300)
    }
}

struct GeneralSettingsView: View {
    @AppStorage("autoHideWindows") private var autoHideWindows: Bool = true
    @AppStorage("autoEnableDND") private var autoEnableDND: Bool = true
    @AppStorage("autoPlayNoise") private var autoPlayNoise: Bool = true
    @AppStorage("defaultVolume") private var defaultVolume: Double = 0.5

    var body: some View {
        Form {
            Section("启动专注时") {
                Toggle("自动隐藏干扰窗口", isOn: $autoHideWindows)
                Toggle("自动开启勿扰模式", isOn: $autoEnableDND)
                Toggle("自动播放白噪音", isOn: $autoPlayNoise)
            }

            Section("音频") {
                VStack(alignment: .leading) {
                    Text("默认音量")
                    Slider(value: $defaultVolume, in: 0...1)
                }
            }
        }
        .padding()
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("FocusGuardian")
                .font(.title2)
                .fontWeight(.bold)

            Text("专注降噪器")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("v1.0.0")
                .font(.caption)
                .foregroundColor(.secondary)

            Divider()

            Text("帮助你专注工作、减少干扰的 macOS 菜单栏工具")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

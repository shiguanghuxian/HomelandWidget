import SwiftUI

struct ThemeSettingsView: View {
    @Binding var selectedTheme: ThemeStyle
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var showsMaoQuote: Bool

    var body: some View {
        Form {
            Section("外观") {
                Picker("主题", selection: $selectedTheme) {
                    ForEach(ThemeStyle.allCases) { theme in
                        HStack {
                            ThemeSwatch(theme: theme)
                            Text(theme.title)
                        }
                        .tag(theme)
                    }
                }

                Picker("默认布局", selection: $selectedLayout) {
                    ForEach(WidgetLayout.allCases) { layout in
                        Text(layout.title).tag(layout)
                    }
                }
            }

            Section("信息") {
                Picker("信息层级", selection: $selectedInfoMode) {
                    ForEach(InfoMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }

                Toggle("显示毛选语句", isOn: $showsMaoQuote)
            }

            Section("规范") {
                Label("官方标志保持标准层，视觉张力用于背景与光影。", systemImage: "checkmark.seal")
                Label("国旗、国徽、党旗、党徽、少先队标志和红领巾均使用标准图片层。", systemImage: "flag")
                Label("无账号、无广告、无远程内容。", systemImage: "lock.shield")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("主题")
    }
}

private struct ThemeSwatch: View {
    let theme: ThemeStyle

    var body: some View {
        HStack(spacing: 0) {
            theme.palette.primary
            theme.palette.secondary
            theme.palette.accent
        }
        .frame(width: 34, height: 18)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(.secondary.opacity(0.25), lineWidth: 0.5)
        )
    }
}

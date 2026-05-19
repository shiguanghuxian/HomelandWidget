import SwiftUI

struct SettingsView: View {
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var showsMaoQuote: Bool

    var body: some View {
        Form {
            Section("小组件") {
                Picker("默认布局", selection: $selectedLayout) {
                    ForEach(WidgetLayout.allCases) { layout in
                        Text(layout.title).tag(layout)
                    }
                }

                Picker("信息层级", selection: $selectedInfoMode) {
                    ForEach(InfoMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }

                Toggle("显示毛选语句", isOn: $showsMaoQuote)
            }

            Section("规范") {
                Label("官方标志保持清晰主体，完整显示。", systemImage: "checkmark.seal")
                Label("旗帜配山河背景，徽章配古迹背景。", systemImage: "photo")
                Label("无账号、无广告、无远程内容。", systemImage: "lock.shield")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("设置")
    }
}

import SwiftUI

struct HelpView: View {
    private let supportEmail = "zuoxiupeng@live.com"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                HelpSection(title: "添加小组件") {
                    HelpRow(
                        icon: "macwindow",
                        title: "macOS 桌面",
                        detail: "在桌面空白处右键，选择“编辑小组件”，搜索“山河屏”，拖到桌面或右侧通知中心。"
                    )
                    HelpRow(
                        icon: "iphone",
                        title: "iPhone 主屏幕",
                        detail: "长按主屏幕空白处，点左上角添加按钮，搜索“山河屏”，选择尺寸后添加。"
                    )
                    HelpRow(
                        icon: "rectangle.grid.1x2",
                        title: "配置内容",
                        detail: "添加后长按小组件进入编辑，可选择标志、风格、主题、布局和信息显示。"
                    )
                }

                HelpSection(title: "显示规范") {
                    HelpRow(
                        icon: "checkmark.seal",
                        title: "官方标志",
                        detail: "国旗、国徽、党旗、党徽、少先队队旗、队徽和红领巾均使用标准图片层，不做变形、滤镜或背景化处理。"
                    )
                    HelpRow(
                        icon: "photo",
                        title: "纹理背景",
                        detail: "山河光影只作为背景氛围使用，macOS 桌面弱化状态下也会保留可见纹理。"
                    )
                    HelpRow(
                        icon: "quote.bubble",
                        title: "文字内容",
                        detail: "毛选语句和节日信息均来自本地静态内容，不请求网络。"
                    )
                }

                HelpSection(title: "联系") {
                    HelpRow(
                        icon: "envelope",
                        title: "反馈邮箱",
                        detail: supportEmail
                    )

                    if let emailURL = URL(string: "mailto:\(supportEmail)") {
                        Link(destination: emailURL) {
                            Label("发送邮件", systemImage: "paperplane")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding(28)
            .frame(maxWidth: 680, alignment: .leading)
        }
        .navigationTitle("山河屏帮助")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("山河屏帮助")
                .font(.largeTitle.weight(.semibold))
            Text("小组件添加、内容配置与显示规范")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct HelpSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)

            VStack(alignment: .leading, spacing: 14) {
                content
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

private struct HelpRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.semibold))
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HelpView()
        .frame(width: 620, height: 680)
}

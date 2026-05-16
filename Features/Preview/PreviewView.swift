import SwiftUI

struct PreviewView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var selectedTheme: ThemeStyle
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var showsMaoQuote: Bool
    @State private var previewFamily: WidgetChromeFamily = .small
    @State private var previewBackdropMode: WidgetPreviewBackdropMode = .normal

    private var asset: HomelandAsset {
        HomelandAssetCatalog.asset(
            symbol: selectedSymbol,
            style: selectedStyle,
            theme: selectedTheme
        )
    }

    var body: some View {
        let textContent = previewTextContent

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                WelcomeHeader(asset: asset)

                WidgetPreviewSurface(
                    asset: asset,
                    infoMode: selectedInfoMode,
                    layout: selectedLayout,
                    date: .now,
                    maoQuote: textContent.maoQuote,
                    encouragementText: textContent.encouragementText,
                    family: previewFamily,
                    backdropMode: previewBackdropMode
                )

                ControlPanel(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedTheme: $selectedTheme,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    previewFamily: $previewFamily,
                    previewBackdropMode: $previewBackdropMode,
                    showsMaoQuote: $showsMaoQuote
                )
            }
            .frame(maxWidth: 980, alignment: .leading)
            .padding()
        }
        .navigationTitle("预览")
    }

    private var previewTextContent: HomelandWidgetTextContent {
        HomelandWidgetTextContent.make(date: .now, showsMaoQuote: showsMaoQuote)
    }
}

private enum WidgetPreviewBackdropMode: String, CaseIterable, Identifiable {
    case normal
    case accented
    case vibrant

    var id: String { rawValue }

    var title: String {
        switch self {
        case .normal: "正常"
        case .accented: "强调色"
        case .vibrant: "桌面弱化"
        }
    }

    var renderStyle: HomelandWidgetRenderStyle {
        switch self {
        case .normal: .fullColor
        case .accented: .accented
        case .vibrant: .vibrant
        }
    }
}

private struct WidgetPreviewSurface: View {
    let asset: HomelandAsset
    let infoMode: InfoMode
    let layout: WidgetLayout
    let date: Date
    let maoQuote: MaoQuote?
    let encouragementText: String?
    let family: WidgetChromeFamily
    let backdropMode: WidgetPreviewBackdropMode

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("系统小组件预览")
                    .font(.headline)
                Spacer(minLength: 12)
                Text("\(family.title) · \(family.detail) · \(backdropMode.title)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HomelandWidgetSurfaceChrome(family: family, usesFixedSize: true) {
                    HomelandWidgetCard(
                        asset: asset,
                        infoMode: infoMode,
                        layout: layout,
                        date: date,
                        maoQuote: maoQuote,
                        encouragementText: encouragementText,
                        isPreview: true,
                        renderStyle: backdropMode.renderStyle
                    )
                }
                .shadow(color: .black.opacity(0.18), radius: 24, y: 12)
                .padding(.vertical, 12)
                .padding(.trailing, 12)
            }
        }
    }
}

private struct WelcomeHeader: View {
    let asset: HomelandAsset

    var body: some View {
        HStack(spacing: 16) {
            Image("launch_hero")
                .resizable()
                .scaledToFill()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text("山河屏")
                    .font(.largeTitle.weight(.semibold))
                    .lineLimit(1)
                Text(asset.subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct ControlPanel: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var selectedTheme: ThemeStyle
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var previewFamily: WidgetChromeFamily
    @Binding var previewBackdropMode: WidgetPreviewBackdropMode
    @Binding var showsMaoQuote: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("标志", selection: $selectedSymbol) {
                ForEach(HomelandSymbol.allCases) { symbol in
                    Label(symbol.title, systemImage: symbol.systemImage)
                        .tag(symbol)
                }
            }

            Picker("风格", selection: $selectedStyle) {
                ForEach(VisualStyle.allCases) { style in
                    Text(style.title).tag(style)
                }
            }

            Picker("主题", selection: $selectedTheme) {
                ForEach(ThemeStyle.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }

            Picker("信息", selection: $selectedInfoMode) {
                ForEach(InfoMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }

            Picker("布局", selection: $selectedLayout) {
                ForEach(WidgetLayout.allCases) { layout in
                    Text(layout.title).tag(layout)
                }
            }

            Picker("尺寸", selection: $previewFamily) {
                ForEach(WidgetChromeFamily.allCases) { family in
                    Text("\(family.title) · \(family.detail)").tag(family)
                }
            }

            Picker("背景", selection: $previewBackdropMode) {
                ForEach(WidgetPreviewBackdropMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }

            Toggle("显示毛选语句", isOn: $showsMaoQuote)
        }
        .pickerStyle(.menu)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

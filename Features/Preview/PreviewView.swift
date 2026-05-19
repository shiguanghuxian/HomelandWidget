import SwiftUI

struct PreviewView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var showsMaoQuote: Bool
    @Binding var wallpaperPlacement: WallpaperPlacement
    @Binding var wallpaperBackgroundBlurRadius: CGFloat
    @Binding var wallpaperShowsSymbolBackdrop: Bool
    @State private var displayMode: PreviewDisplayMode = .combined
    @State private var previewFamily: WidgetChromeFamily = .medium
    @State private var previewBackdropMode: WidgetPreviewBackdropMode = .normal
    @State private var showsControlSheet = false

    private var renderState: PreviewRenderState {
        PreviewRenderState(
            symbol: selectedSymbol,
            style: selectedStyle,
            infoMode: selectedInfoMode,
            layout: selectedLayout,
            showsMaoQuote: showsMaoQuote,
            wallpaperPlacement: wallpaperPlacement,
            wallpaperBackgroundBlurRadius: wallpaperBackgroundBlurRadius,
            wallpaperShowsSymbolBackdrop: wallpaperShowsSymbolBackdrop
        )
    }

    var body: some View {
#if os(iOS)
        iosBody
#else
        macBody
#endif
    }

#if os(iOS)
    private var iosBody: some View {
        let date = Date.now
        let textContent = renderState.textContent(date: date)

        return GeometryReader { proxy in
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    PreviewCompactHeader(asset: renderState.asset)
                    Spacer(minLength: 8)
                    Button {
                        showsControlSheet = true
                    } label: {
                        Label("调整", systemImage: "slider.horizontal.3")
                    }
                    .buttonStyle(.bordered)
                }

                previewModePicker

                PreviewStage(
                    mode: displayMode,
                    state: renderState,
                    textContent: textContent,
                    date: date,
                    family: previewFamily,
                    backdropMode: previewBackdropMode
                )
                .frame(maxWidth: .infinity, maxHeight: max(320, proxy.size.height - 112), alignment: .center)
            }
            .padding(.horizontal)
            .padding(.top, 10)
        }
        .sheet(isPresented: $showsControlSheet) {
            NavigationStack {
                ScrollView {
                    PreviewControlPanel(
                        selectedSymbol: $selectedSymbol,
                        selectedStyle: $selectedStyle,
                        selectedInfoMode: $selectedInfoMode,
                        selectedLayout: $selectedLayout,
                        previewFamily: $previewFamily,
                        previewBackdropMode: $previewBackdropMode,
                        showsMaoQuote: $showsMaoQuote
                    )
                    .padding()
                }
                .navigationTitle("预览设置")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("完成") {
                            showsControlSheet = false
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .navigationTitle("预览")
        .navigationBarTitleDisplayMode(.inline)
    }
#else
    private var macBody: some View {
        let date = Date.now
        let textContent = renderState.textContent(date: date)

        return HStack(alignment: .top, spacing: 18) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PreviewHeader(asset: renderState.asset)
                    previewModePicker

                    PreviewStage(
                        mode: displayMode,
                        state: renderState,
                        textContent: textContent,
                        date: date,
                        family: previewFamily,
                        backdropMode: previewBackdropMode
                    )
                }
                .frame(maxWidth: 960, alignment: .leading)
                .padding()
            }

            ScrollView {
                PreviewControlPanel(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    selectedInfoMode: $selectedInfoMode,
                    selectedLayout: $selectedLayout,
                    previewFamily: $previewFamily,
                    previewBackdropMode: $previewBackdropMode,
                    showsMaoQuote: $showsMaoQuote
                )
                .padding([.top, .trailing, .bottom])
            }
            .frame(width: 390)
        }
        .navigationTitle("预览")
    }
#endif

    private var previewModePicker: some View {
        Picker("预览内容", selection: $displayMode) {
            ForEach(PreviewDisplayMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
}

enum WidgetPreviewBackdropMode: String, CaseIterable, Identifiable {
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

private struct PreviewHeader: View {
    let asset: HomelandAsset

    var body: some View {
        HStack(spacing: 16) {
            Image("launch_hero")
                .resizable()
                .scaledToFill()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text("效果预览")
                    .font(.largeTitle.weight(.semibold))
                    .lineLimit(1)
                Text("\(asset.title) · 小组件与壁纸同步查看")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct PreviewCompactHeader: View {
    let asset: HomelandAsset

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("效果预览")
                .font(.headline.weight(.semibold))
                .lineLimit(1)
            Text("\(asset.title) · \(asset.subtitle)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct PreviewControlPanel: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var selectedInfoMode: InfoMode
    @Binding var selectedLayout: WidgetLayout
    @Binding var previewFamily: WidgetChromeFamily
    @Binding var previewBackdropMode: WidgetPreviewBackdropMode
    @Binding var showsMaoQuote: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("预览设置")
                .font(.headline)

            Picker("主体", selection: $selectedSymbol) {
                ForEach(HomelandSymbol.displayOrder) { symbol in
                    Label(symbol.title, systemImage: symbol.systemImage)
                        .tag(symbol)
                }
            }

            Picker("风格", selection: $selectedStyle) {
                ForEach(VisualStyle.allCases) { style in
                    Text(style.title).tag(style)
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

            Picker("小组件尺寸", selection: $previewFamily) {
                ForEach(WidgetChromeFamily.allCases) { family in
                    Text("\(family.title) · \(family.detail)").tag(family)
                }
            }

            Picker("小组件背景", selection: $previewBackdropMode) {
                ForEach(WidgetPreviewBackdropMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }

            Toggle("显示毛选语句", isOn: $showsMaoQuote)
        }
        .pickerStyle(.menu)
        .padding()
        .frame(maxWidth: 430, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

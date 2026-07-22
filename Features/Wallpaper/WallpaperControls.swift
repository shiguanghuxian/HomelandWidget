import SwiftUI

#if os(macOS)
import UniformTypeIdentifiers
#endif

enum WallpaperExportState: Equatable {
    case idle
    case working
    case success(String)
    case failure(String)

    var isWorking: Bool {
        self == .working
    }

    var message: String? {
        switch self {
        case .idle, .working:
            nil
        case .success(let message), .failure(let message):
            message
        }
    }

    var isSuccess: Bool {
        if case .success = self {
            return true
        }

        return false
    }

    var isFailure: Bool {
        if case .failure = self {
            return true
        }

        return false
    }
}

struct WallpaperControlPanel: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    @Binding var textScale: CGFloat
    @Binding var dragTarget: WallpaperCanvasEditableLayer
    @Binding var backgroundSource: WallpaperBackgroundSource
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @Binding var showsText: Bool
    let outputSizeDescription: String
    let exportState: WallpaperExportState
    let exportedURL: URL?
    let exportAction: () -> Void
    let setDesktopWallpaperAction: () -> Void
    var showsTouchPreview = false
    @State private var showsFineControls = false
#if os(macOS)
    @State private var showsBackgroundFileImporter = false
    @State private var backgroundImportState: WallpaperBackgroundControlImportState = .idle
#endif

    var body: some View {
#if os(iOS)
        if showsTouchPreview {
            touchBody
        } else {
            standardBody
        }
#else
        standardBody
#endif
    }

    private var standardBody: some View {
        VStack(alignment: .leading, spacing: 18) {
            selectionControls
            backgroundControls
#if os(macOS)
            dragTargetControls
#endif
            placementControls
            textPlacementControls
            exportControls
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

#if os(iOS)
    private var touchBody: some View {
        VStack(alignment: .leading, spacing: 16) {
            touchEditor
            quickToggles
            backgroundControls

            DisclosureGroup(isExpanded: $showsFineControls) {
                VStack(alignment: .leading, spacing: 16) {
                    selectionControls
                    placementAdjustmentControls
                    textPlacementControls
                }
                .padding(.top, 10)
            } label: {
                Label("精细调整", systemImage: "slider.horizontal.3")
                    .font(.headline)
            }

            exportControls
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var touchEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("当前壁纸")
                        .font(.headline)
                    Text("\(selectedSymbol.title) · \(selectedStyle.title)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Label(outputSizeDescription, systemImage: WallpaperDevice.outputSymbolName)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .labelStyle(.iconOnly)
                    .accessibilityLabel(outputSizeDescription)
            }

            InteractiveWallpaperPreview(
                config: touchPreviewConfig,
                placement: $placement,
                textPlacement: $textPlacement
            )
                .frame(maxWidth: 250)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private var quickToggles: some View {
        VStack(spacing: 8) {
            Toggle("毛选文字", isOn: $showsText)
            Toggle("虚化主体", isOn: $showsSymbolBackdrop)
        }
        .font(.subheadline.weight(.medium))
    }
#endif

    private var selectionControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("素材")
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

#if os(macOS)
            Toggle("虚化主体背景", isOn: $showsSymbolBackdrop)

            Toggle("叠加毛选和激励语", isOn: $showsText)
#endif
        }
        .pickerStyle(.menu)
    }

    @ViewBuilder
    private var backgroundControls: some View {
#if os(macOS)
        WallpaperPanelSection(title: "底图", systemImage: "photo") {
            WallpaperBackgroundSourceStatus(
                source: backgroundSource,
                detail: "可直接用当前桌面壁纸作为底图，再叠加主体。"
            )

            Button {
                importCurrentDesktopWallpaper()
            } label: {
                Label(backgroundImportState.isWorking ? "读取中" : "使用当前桌面壁纸", systemImage: "desktopcomputer")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(backgroundImportState.isWorking)

            HStack(spacing: 10) {
                Button {
                    showsBackgroundFileImporter = true
                } label: {
                    Label("选择图片", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(backgroundImportState.isWorking)

                Button {
                    backgroundSource = .builtInAsset
                    backgroundImportState = .idle
                } label: {
                    Label("恢复内置", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(backgroundImportState.isWorking || !backgroundSource.isCustomImage)
            }
            .controlSize(.regular)

            if let message = backgroundImportState.message {
                WallpaperStatusLabel(message: message, isSuccess: backgroundImportState.isSuccess)
            }
        }
        .fileImporter(
            isPresented: $showsBackgroundFileImporter,
            allowedContentTypes: [.image]
        ) { result in
            importSelectedBackgroundFile(result)
        }
#else
        EmptyView()
#endif
    }

    private var placementControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("主体位置")
                    .font(.headline)
                Spacer()
                Button("重置") {
                    placement = .default
                }
                .buttonStyle(.borderless)
            }

            placementAdjustmentControls
        }
    }

#if os(macOS)
    private var dragTargetControls: some View {
        WallpaperPanelSection(title: "拖动对象", systemImage: "cursorarrow.motionlines") {
            Picker("拖动对象", selection: $dragTarget) {
                ForEach(WallpaperCanvasEditableLayer.allCases) { layer in
                    Text(layer.title).tag(layer)
                }
            }
            .pickerStyle(.segmented)

            Label(
                showsText ? "选择“文字”后，可在预览任意位置拖动毛选浮层。" : "开启“叠加毛选和激励语”后，可以选择并拖动文字。",
                systemImage: showsText ? "hand.draw" : "text.badge.xmark"
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
#endif

    private var placementAdjustmentControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            WallpaperPositionPresetGrid(placement: $placement)

            Label("直接在壁纸预览里拖动主体调整位置，双击可复位。", systemImage: "hand.draw")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            SliderRow(
                title: "主体大小",
                value: scaleBinding,
                range: WallpaperDevice.subjectScaleRange
            )
            SliderRow(
                title: "背景模糊",
                value: backgroundBlurBinding,
                range: Double(WallpaperRenderConfig.backgroundBlurRange.lowerBound)...Double(WallpaperRenderConfig.backgroundBlurRange.upperBound),
                valueFormatter: { String(format: "%.0f", $0) }
            )
        }
    }

    private var textPlacementControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("文字位置")
                    .font(.headline)
                Spacer()
                Button("重置") {
                    textPlacement = .default
                    textScale = WallpaperRenderConfig.defaultTextScale
                }
                .buttonStyle(.borderless)
            }

            SliderRow(
                title: "文字大小",
                value: textScaleBinding,
                range: Double(WallpaperRenderConfig.textScaleRange.lowerBound)...Double(WallpaperRenderConfig.textScaleRange.upperBound)
            )

            WallpaperTextPositionPresetGrid(placement: $textPlacement)

            Label("开启毛选后，可直接拖动画布上的文字调整位置。", systemImage: "text.cursor")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var exportControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(outputSizeDescription, systemImage: WallpaperDevice.outputSymbolName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
#if os(macOS)
                Button {
                    setDesktopWallpaperAction()
                } label: {
                    Label(exportState.isWorking ? "设置中" : "设为桌面", systemImage: "desktopcomputer")
                }
                .buttonStyle(.borderedProminent)
                .disabled(exportState.isWorking)
#endif

                Button {
                    exportAction()
                } label: {
                    Label(exportState.isWorking ? "生成中" : WallpaperDevice.saveButtonTitle, systemImage: "square.and.arrow.down")
                }
                .buttonStyle(exportButtonStyle)
                .disabled(exportState.isWorking)

                if let exportedURL {
                    ShareLink(item: exportedURL) {
                        Label("分享", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.bordered)
                }
            }

#if os(iOS)
            Text("iOS 公开接口暂不允许 App 直接设置系统壁纸。保存后在相册里打开图片，点分享，再选择“用作墙纸”。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
#endif

            if let message = exportState.message {
                Label(message, systemImage: exportState.isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(exportState.isSuccess ? .green : .orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var exportButtonStyle: some PrimitiveButtonStyle {
#if os(macOS)
        .bordered
#else
        .borderedProminent
#endif
    }

#if os(iOS)
    private var touchPreviewConfig: WallpaperRenderConfig {
        let asset = HomelandAssetCatalog.asset(symbol: selectedSymbol, style: selectedStyle)
        let textContent = HomelandWidgetTextContent.make(date: .now, showsMaoQuote: showsText)
        return WallpaperRenderConfig(
            asset: asset,
            backgroundSource: backgroundSource,
            placement: placement,
            textPlacement: textPlacement,
            textScale: textScale,
            outputSize: WallpaperDevice.currentOutputSize,
            maoQuote: showsText ? textContent.maoQuote : nil,
            encouragementText: showsText ? textContent.encouragementText : nil,
            backgroundBlurRadius: backgroundBlurRadius,
            showsSymbolBackdrop: showsSymbolBackdrop
        )
    }
#endif

#if os(macOS)
    private func importCurrentDesktopWallpaper() {
        guard !backgroundImportState.isWorking else { return }
        backgroundImportState = .working

        Task {
            do {
                backgroundSource = try await WallpaperBackgroundImageStore.importCurrentDesktopWallpaper()
                backgroundImportState = .success("已使用当前桌面壁纸作为底图。")
            } catch {
                backgroundImportState = .failure(error.localizedDescription)
            }
        }
    }

    private func importSelectedBackgroundFile(_ result: Result<URL, Error>) {
        guard !backgroundImportState.isWorking else { return }

        do {
            let url = try result.get()
            backgroundImportState = .working

            Task {
                do {
                    backgroundSource = try await WallpaperBackgroundImageStore.importImageFile(url)
                    backgroundImportState = .success("已使用自选图片作为底图。")
                } catch {
                    backgroundImportState = .failure(error.localizedDescription)
                }
            }
        } catch {
            backgroundImportState = .failure(error.localizedDescription)
        }
    }
#endif

    private var scaleBinding: Binding<Double> {
        Binding(
            get: { Double(placement.subjectScale) },
            set: { placement.subjectScale = WallpaperPlacement.clampedSubjectScale(CGFloat($0)) }
        )
    }

    private var backgroundBlurBinding: Binding<Double> {
        Binding(
            get: { Double(backgroundBlurRadius) },
            set: { backgroundBlurRadius = WallpaperRenderConfig.clampedBackgroundBlurRadius(CGFloat($0)) }
        )
    }

    private var textScaleBinding: Binding<Double> {
        Binding(
            get: { Double(textScale) },
            set: { textScale = WallpaperRenderConfig.clampedTextScale(CGFloat($0)) }
        )
    }
}

private enum WallpaperBackgroundControlImportState: Equatable {
    case idle
    case working
    case success(String)
    case failure(String)

    var isWorking: Bool {
        self == .working
    }

    var isSuccess: Bool {
        if case .success = self {
            return true
        }

        return false
    }

    var message: String? {
        switch self {
        case .idle, .working:
            nil
        case .success(let message), .failure(let message):
            message
        }
    }
}

struct WallpaperPositionPresetGrid: View {
    @Binding var placement: WallpaperPlacement

    private let columns = Array(repeating: GridItem(.flexible(minimum: 74), spacing: 8), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(WallpaperAnchor.allCases) { anchor in
                Button {
                    placement = .preset(anchor: anchor, subjectScale: placement.subjectScale)
                } label: {
                    Text(anchor.title)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(selectedAnchor == anchor ? .white : .primary)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(selectedAnchor == anchor ? Color.accentColor : Color.secondary.opacity(0.12))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var selectedAnchor: WallpaperAnchor? {
        WallpaperAnchor.nearest(to: placement)
    }
}

struct WallpaperTextPositionPresetGrid: View {
    @Binding var placement: WallpaperTextPlacement

    private let columns = Array(repeating: GridItem(.flexible(minimum: 74), spacing: 8), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(WallpaperAnchor.allCases) { anchor in
                Button {
                    placement = .preset(anchor: anchor)
                } label: {
                    Text(anchor.title)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(selectedAnchor == anchor ? .white : .primary)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(selectedAnchor == anchor ? Color.accentColor : Color.secondary.opacity(0.12))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var selectedAnchor: WallpaperAnchor? {
        WallpaperAnchor.nearest(to: placement)
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var valueFormatter: ((Double) -> String)?

    init(
        title: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        valueFormatter: ((Double) -> String)? = nil
    ) {
        self.title = title
        _value = value
        self.range = range
        self.valueFormatter = valueFormatter
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption.weight(.medium))
                Spacer()
                Text(valueText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Slider(value: $value, in: range)
        }
    }

    private var valueText: String {
        if let valueFormatter {
            return valueFormatter(value)
        }

        if range.lowerBound < 0 {
            return String(format: "%+.2f", value)
        }

        return String(format: "%.0f%%", value * 100)
    }
}

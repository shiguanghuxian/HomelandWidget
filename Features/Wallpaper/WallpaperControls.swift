import SwiftUI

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
}

struct WallpaperControlPanel: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var placement: WallpaperPlacement
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @Binding var showsText: Bool
    let outputSizeDescription: String
    let exportState: WallpaperExportState
    let exportedURL: URL?
    let exportAction: () -> Void
    let setDesktopWallpaperAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            selectionControls
            placementControls
            exportControls
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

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

            Toggle("虚化主体背景", isOn: $showsSymbolBackdrop)

            Toggle("叠加毛选和激励语", isOn: $showsText)
        }
        .pickerStyle(.menu)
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

            WallpaperAnchorGrid(selectedAnchor: anchorBinding)

            VStack(alignment: .leading, spacing: 10) {
                SliderRow(
                    title: "水平微调",
                    value: horizontalBinding,
                    range: -1...1
                )
                SliderRow(
                    title: "垂直微调",
                    value: verticalBinding,
                    range: -1...1
                )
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

    private var anchorBinding: Binding<WallpaperAnchor> {
        Binding(
            get: { placement.anchor },
            set: { placement.anchor = $0 }
        )
    }

    private var horizontalBinding: Binding<Double> {
        Binding(
            get: { Double(placement.horizontalAdjustment) },
            set: { placement.horizontalAdjustment = WallpaperPlacement.clampedAdjustment(CGFloat($0)) }
        )
    }

    private var verticalBinding: Binding<Double> {
        Binding(
            get: { Double(placement.verticalAdjustment) },
            set: { placement.verticalAdjustment = WallpaperPlacement.clampedAdjustment(CGFloat($0)) }
        )
    }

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
}

private struct WallpaperAnchorGrid: View {
    @Binding var selectedAnchor: WallpaperAnchor

    private let columns = Array(repeating: GridItem(.fixed(74), spacing: 8), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(WallpaperAnchor.allCases) { anchor in
                Button {
                    selectedAnchor = anchor
                } label: {
                    Text(anchor.title)
                        .font(.caption.weight(.semibold))
                        .frame(width: 74, height: 38)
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
}

private struct SliderRow: View {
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

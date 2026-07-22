import SwiftUI

struct GalleryView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var wallpaperPlacement: WallpaperPlacement
    @Binding var wallpaperTextPlacement: WallpaperTextPlacement
    @Binding var wallpaperTextScale: CGFloat
    @Binding var wallpaperBackgroundSource: WallpaperBackgroundSource
    @Binding var wallpaperBackgroundBlurRadius: CGFloat
    @Binding var wallpaperShowsSymbolBackdrop: Bool
    @Binding var showsMaoQuote: Bool
    @State private var productMode: GalleryProductMode = .widget
    @State private var previewFamily: WidgetChromeFamily = .medium
    @State private var selectedFilter: GallerySymbolFilter = .all
    @State private var wallpaperEditorSession: WallpaperEditorSession?

    private let wallpaperColumns = [
        GridItem(.adaptive(minimum: 300, maximum: 420), spacing: 16)
    ]

    private var widgetColumns: [GridItem] {
#if os(macOS)
        let minimumWidth: CGFloat = previewFamily == .small ? 220 : 320
        let maximumWidth: CGFloat = previewFamily == .small ? 280 : 420
        return [
            GridItem(.adaptive(minimum: minimumWidth, maximum: maximumWidth), spacing: 16)
        ]
#else
        let previewWidth = WidgetPreviewSizing.actualSize(for: previewFamily).width
        let columnWidth = min(max(previewWidth + 20, 220), 780)
        return [
            GridItem(.adaptive(minimum: columnWidth, maximum: columnWidth), spacing: 16)
        ]
#endif
    }

    private var filteredAssets: [HomelandAsset] {
        HomelandAssetCatalog.allAssets.filter(selectedFilter.matches)
    }

    var body: some View {
#if os(iOS)
        galleryContent
            .navigationTitle("素材库")
            .fullScreenCover(item: $wallpaperEditorSession) { _ in
                WallpaperEditorView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    placement: $wallpaperPlacement,
                    textPlacement: $wallpaperTextPlacement,
                    textScale: $wallpaperTextScale,
                    backgroundSource: $wallpaperBackgroundSource,
                    backgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    showsSymbolBackdrop: $wallpaperShowsSymbolBackdrop,
                    showsText: $showsMaoQuote
                )
            }
#else
        Group {
            if wallpaperEditorSession != nil {
                MacWallpaperEditorView(
                    selectedSymbol: $selectedSymbol,
                    selectedStyle: $selectedStyle,
                    placement: $wallpaperPlacement,
                    textPlacement: $wallpaperTextPlacement,
                    textScale: $wallpaperTextScale,
                    backgroundSource: $wallpaperBackgroundSource,
                    backgroundBlurRadius: $wallpaperBackgroundBlurRadius,
                    showsSymbolBackdrop: $wallpaperShowsSymbolBackdrop,
                    showsText: $showsMaoQuote
                ) {
                    wallpaperEditorSession = nil
                }
            } else {
                galleryContent
                    .navigationTitle("素材库")
            }
        }
#endif
    }

    private var galleryContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerControls

            switch productMode {
            case .widget:
                widgetGallery
            case .wallpaper:
                wallpaperGallery
            }
        }
    }

    private var headerControls: some View {
#if os(iOS)
        iosHeaderControls
#else
        VStack(alignment: .leading, spacing: 10) {
            Picker("用途", selection: $productMode) {
                ForEach(GalleryProductMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    filterPicker
                    countLabel
                    Spacer(minLength: 0)
                    modeSpecificHeaderControl
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        filterPicker
                        countLabel
                        Spacer(minLength: 0)
                    }
                    modeSpecificHeaderControl
                }
            }
        }
        .padding([.horizontal, .top])
#endif
    }

#if os(iOS)
    private var iosHeaderControls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("用途", selection: $productMode) {
                ForEach(GalleryProductMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            GalleryFilterChipStrip(selection: $selectedFilter)

            if productMode == .widget {
                WidgetFamilyChipStrip(selection: $previewFamily)
            } else {
                Label(WallpaperDevice.outputSizeDescription, systemImage: WallpaperDevice.outputSymbolName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }
#endif

    private var filterPicker: some View {
        Picker("类型", selection: $selectedFilter) {
            ForEach(GallerySymbolFilter.allCases) { filter in
                Label(filter.title, systemImage: filter.systemImage)
                    .tag(filter)
            }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: 220, alignment: .leading)
    }

    private var countLabel: some View {
        Text("\(filteredAssets.count) 款")
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private var modeSpecificHeaderControl: some View {
        switch productMode {
        case .widget:
            Picker("预览尺寸", selection: $previewFamily) {
                ForEach(WidgetChromeFamily.allCases) { family in
                    Text(family.title).tag(family)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 360)
        case .wallpaper:
            Label(WallpaperDevice.outputSizeDescription, systemImage: WallpaperDevice.outputSymbolName)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var widgetGallery: some View {
#if os(iOS)
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredAssets) { asset in
                    Button {
                        selectWidgetAsset(asset)
                    } label: {
                        GalleryAssetTile(
                            asset: asset,
                            previewFamily: previewFamily,
                            isSelected: asset.symbol == selectedSymbol && asset.style == selectedStyle
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(asset.accessibilityLabel)
                }
            }
            .padding()
        }
#else
        ScrollView {
            LazyVGrid(columns: widgetColumns, spacing: 16) {
                ForEach(filteredAssets) { asset in
                    Button {
                        selectWidgetAsset(asset)
                    } label: {
                        GalleryAssetTile(
                            asset: asset,
                            previewFamily: previewFamily,
                            isSelected: asset.symbol == selectedSymbol && asset.style == selectedStyle
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(asset.accessibilityLabel)
                }
            }
            .padding()
        }
#endif
    }

    @ViewBuilder
    private var wallpaperGallery: some View {
#if os(iOS)
        ScrollView {
            VStack(alignment: .center, spacing: 18) {
                wallpaperAssetGrid
            }
            .padding()
        }
#else
        ScrollView {
            wallpaperAssetGrid
                .padding()
        }
#endif
    }

    private var wallpaperAssetGrid: some View {
#if os(iOS)
        LazyVStack(spacing: 16) {
            wallpaperAssetButtons
        }
#else
        LazyVGrid(columns: wallpaperColumns, spacing: 16) {
            wallpaperAssetButtons
        }
#endif
    }

    @ViewBuilder
    private var wallpaperAssetButtons: some View {
        ForEach(filteredAssets) { asset in
            Button {
                openWallpaperEditor(asset)
            } label: {
                GalleryWallpaperAssetTile(
                    asset: HomelandAssetCatalog.asset(
                        symbol: asset.symbol,
                        style: asset.style
                    ),
                    placement: wallpaperPlacement,
                    textPlacement: wallpaperTextPlacement,
                    textScale: wallpaperTextScale,
                    backgroundSource: wallpaperBackgroundSource,
                    backgroundBlurRadius: wallpaperBackgroundBlurRadius,
                    showsSymbolBackdrop: wallpaperShowsSymbolBackdrop,
                    showsText: showsMaoQuote,
                    isSelected: asset.symbol == selectedSymbol && asset.style == selectedStyle
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(asset.accessibilityLabel)，壁纸")
        }
    }

    private func selectWidgetAsset(_ asset: HomelandAsset) {
        selectedSymbol = asset.symbol
        selectedStyle = asset.style
        WidgetRefreshService.reloadGlanceTimelines()
    }

    private func openWallpaperEditor(_ asset: HomelandAsset) {
        selectedSymbol = asset.symbol
        selectedStyle = asset.style
        wallpaperEditorSession = WallpaperEditorSession(symbol: asset.symbol, style: asset.style)
    }
}

private struct GalleryAssetTile: View {
    let asset: HomelandAsset
    let previewFamily: WidgetChromeFamily
    var isSelected = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                WidgetFamilyPreview(
                    family: previewFamily,
                    asset: asset,
                    infoMode: .festival,
                    layout: .emblemCard,
                    date: .now
                )
                .padding(.vertical, 2)
                .padding(.trailing, 2)
            }
            .frame(height: WidgetPreviewSizing.actualSize(for: previewFamily).height + 4)

            tileCaption
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
        }
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var tileCaption: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(asset.title)
                .font(.headline)
                .lineLimit(1)
            Text(asset.style.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text("\(previewFamily.title) · \(previewFamily.detail)")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

private struct GalleryWallpaperAssetTile: View {
    let asset: HomelandAsset
    let placement: WallpaperPlacement
    let textPlacement: WallpaperTextPlacement
    let textScale: CGFloat
    let backgroundSource: WallpaperBackgroundSource
    let backgroundBlurRadius: CGFloat
    let showsSymbolBackdrop: Bool
    let showsText: Bool
    var isSelected = false

    private var outputSize: CGSize {
        WallpaperDevice.currentOutputSize
    }

    var body: some View {
        let textContent = HomelandWidgetTextContent.make(date: .now, showsMaoQuote: showsText)
        let config = WallpaperRenderConfig(
            asset: asset,
            backgroundSource: backgroundSource,
            placement: placement,
            textPlacement: textPlacement,
            textScale: textScale,
            outputSize: outputSize,
            maoQuote: showsText ? textContent.maoQuote : nil,
            encouragementText: showsText ? textContent.encouragementText : nil,
            backgroundBlurRadius: backgroundBlurRadius,
            showsSymbolBackdrop: showsSymbolBackdrop
        )

        VStack(alignment: .leading, spacing: 10) {
            WallpaperThumbnailCanvas(config: config)
                .frame(maxWidth: outputSize.width > outputSize.height ? 320 : 190)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: .black.opacity(0.16), radius: 14, y: 8)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(asset.title)
                        .font(.headline)
                        .lineLimit(1)

                    if backgroundSource.isCustomImage {
                        Text("自选底图")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule(style: .continuous).fill(Color.accentColor))
                    }
                }
                Text("适配\(WallpaperDevice.outputSizeDescription)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
        }
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

#if os(iOS)
private struct GalleryFilterChipStrip: View {
    @Binding var selection: GallerySymbolFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(GallerySymbolFilter.allCases) { filter in
                    GalleryChip(
                        title: filter.title,
                        systemImage: filter.systemImage,
                        isSelected: selection == filter
                    ) {
                        selection = filter
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
}

private struct WidgetFamilyChipStrip: View {
    @Binding var selection: WidgetChromeFamily

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WidgetChromeFamily.allCases) { family in
                    GalleryChip(
                        title: family.title,
                        systemImage: family.systemImage,
                        subtitle: family.detail,
                        isSelected: selection == family
                    ) {
                        selection = family
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
    }
}

private struct GalleryChip: View {
    let title: String
    let systemImage: String
    var subtitle: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(isSelected ? .white.opacity(0.82) : .secondary)
                    }
                }
            }
            .foregroundStyle(isSelected ? .white : .primary)
            .padding(.horizontal, 12)
            .frame(minHeight: subtitle == nil ? 38 : 48)
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected ? Color.accentColor : Color.secondary.opacity(0.12))
            )
        }
        .buttonStyle(.plain)
    }
}

private extension WidgetChromeFamily {
    var systemImage: String {
        switch self {
        case .small:
            "square"
        case .medium:
            "rectangle"
        case .large:
            "rectangle.portrait"
        case .extraLarge:
            "rectangle.split.3x1"
        }
    }
}
#endif

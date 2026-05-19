import SwiftUI

struct GalleryView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var wallpaperPlacement: WallpaperPlacement
    @Binding var wallpaperBackgroundBlurRadius: CGFloat
    @Binding var wallpaperShowsSymbolBackdrop: Bool
    @Binding var showsMaoQuote: Bool
    @State private var productMode: GalleryProductMode = .widget
    @State private var previewFamily: WidgetChromeFamily = .medium
    @State private var selectedFilter: GallerySymbolFilter = .all
    @State private var exportState: WallpaperExportState = .idle
    @State private var exportedURL: URL?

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

    private var renderState: PreviewRenderState {
        PreviewRenderState(
            symbol: selectedSymbol,
            style: selectedStyle,
            showsMaoQuote: showsMaoQuote,
            wallpaperPlacement: wallpaperPlacement,
            wallpaperBackgroundBlurRadius: wallpaperBackgroundBlurRadius,
            wallpaperShowsSymbolBackdrop: wallpaperShowsSymbolBackdrop
        )
    }

    private var wallpaperConfig: WallpaperRenderConfig {
        renderState.wallpaperConfig(outputSize: WallpaperDevice.currentOutputSize, date: .now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerControls

            switch productMode {
            case .widget:
                widgetGallery
            case .wallpaper:
                wallpaperGallery
            }
        }
        .navigationTitle("素材库")
    }

    private var headerControls: some View {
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
    }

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
                        GalleryAssetTile(asset: asset, previewFamily: previewFamily)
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
                        GalleryAssetTile(asset: asset, previewFamily: previewFamily)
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
                wallpaperControls
                    .frame(maxWidth: .infinity)
                wallpaperAssetGrid
            }
            .padding()
        }
#else
        HStack(alignment: .top, spacing: 16) {
            ScrollView {
                wallpaperAssetGrid
                    .padding()
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    wallpaperPreview
                    wallpaperControls
                }
                .padding([.top, .trailing, .bottom])
            }
            .frame(maxWidth: 470)
        }
#endif
    }

    private var wallpaperPreview: some View {
        WallpaperPreview(config: wallpaperConfig)
#if os(iOS)
            .frame(maxWidth: 430)
#else
            .frame(maxWidth: 460)
#endif
    }

    private var wallpaperControls: some View {
        WallpaperControlPanel(
            selectedSymbol: $selectedSymbol,
            selectedStyle: $selectedStyle,
            placement: $wallpaperPlacement,
            backgroundBlurRadius: $wallpaperBackgroundBlurRadius,
            showsSymbolBackdrop: $wallpaperShowsSymbolBackdrop,
            showsText: $showsMaoQuote,
            outputSizeDescription: WallpaperDevice.outputSizeDescription,
            exportState: exportState,
            exportedURL: exportedURL,
            exportAction: exportWallpaper,
            setDesktopWallpaperAction: setDesktopWallpaper
        )
    }

    private var wallpaperAssetGrid: some View {
        LazyVGrid(columns: wallpaperColumns, spacing: 16) {
            ForEach(filteredAssets) { asset in
                Button {
                    selectedSymbol = asset.symbol
                    selectedStyle = asset.style
                } label: {
                    GalleryWallpaperAssetTile(
                        asset: HomelandAssetCatalog.asset(
                            symbol: asset.symbol,
                            style: asset.style
                        ),
                        placement: wallpaperPlacement,
                        backgroundBlurRadius: wallpaperBackgroundBlurRadius,
                        showsSymbolBackdrop: wallpaperShowsSymbolBackdrop,
                        showsText: showsMaoQuote
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(asset.accessibilityLabel)，壁纸")
            }
        }
    }

    private func exportWallpaper() {
        guard !exportState.isWorking else { return }
        exportState = .working

        Task {
            do {
                let result = try await WallpaperExportService.renderSaveAndPrepareShare(config: wallpaperConfig)
                exportedURL = result.fileURL
                exportState = .success(WallpaperDevice.successMessage)
            } catch {
                exportState = .failure(error.localizedDescription)
            }
        }
    }

    private func selectWidgetAsset(_ asset: HomelandAsset) {
        selectedSymbol = asset.symbol
        selectedStyle = asset.style
        WidgetRefreshService.reloadGlanceTimelines()
    }

    private func setDesktopWallpaper() {
#if os(macOS)
        guard !exportState.isWorking else { return }
        exportState = .working

        Task {
            do {
                let result = try await WallpaperExportService.renderAndSetDesktopWallpaper(config: wallpaperConfig)
                exportedURL = result.fileURL
                exportState = .success("已设为当前桌面壁纸。")
            } catch {
                exportState = .failure(error.localizedDescription)
            }
        }
#endif
    }
}

private struct GalleryAssetTile: View {
    let asset: HomelandAsset
    let previewFamily: WidgetChromeFamily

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
    let backgroundBlurRadius: CGFloat
    let showsSymbolBackdrop: Bool
    let showsText: Bool

    private var outputSize: CGSize {
        WallpaperDevice.currentOutputSize
    }

    var body: some View {
        let textContent = HomelandWidgetTextContent.make(date: .now, showsMaoQuote: showsText)
        let config = WallpaperRenderConfig(
            asset: asset,
            placement: placement,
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
                Text(asset.title)
                    .font(.headline)
                    .lineLimit(1)
                Text("适配\(WallpaperDevice.outputSizeDescription)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

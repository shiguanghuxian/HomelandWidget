import SwiftUI

struct WallpaperView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @State private var placement = WallpaperPlacement.default
    @State private var textPlacement = WallpaperTextPlacement.default
    @State private var textScale = WallpaperRenderConfig.defaultTextScale
    @State private var backgroundSource = WallpaperBackgroundSource.builtInAsset
    @State private var backgroundBlurRadius = WallpaperRenderConfig.defaultBackgroundBlurRadius
    @State private var showsSymbolBackdrop = false
    @State private var showsText = false
    @State private var dragTarget: WallpaperCanvasEditableLayer = .subject
    @State private var textContent = HomelandWidgetTextContent.make(date: .now, showsMaoQuote: true)
    @State private var exportState: WallpaperExportState = .idle
    @State private var exportedURL: URL?

    private var asset: HomelandAsset {
        HomelandAssetCatalog.asset(
            symbol: selectedSymbol,
            style: selectedStyle
        )
    }

    private var renderConfig: WallpaperRenderConfig {
        WallpaperRenderConfig(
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

    var body: some View {
#if os(iOS)
        WallpaperEditorView(
            selectedSymbol: $selectedSymbol,
            selectedStyle: $selectedStyle,
            placement: $placement,
            textPlacement: $textPlacement,
            textScale: $textScale,
            backgroundSource: $backgroundSource,
            backgroundBlurRadius: $backgroundBlurRadius,
            showsSymbolBackdrop: $showsSymbolBackdrop,
            showsText: $showsText
        )
#else
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                contentLayout
            }
            .frame(maxWidth: 980, alignment: .leading)
            .padding()
        }
        .navigationTitle("壁纸")
#endif
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("爱国风格壁纸")
                .font(.largeTitle.weight(.semibold))
                .lineLimit(1)
            Text(WallpaperDevice.headerDescription)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var wallpaperPreview: some View {
        InteractiveWallpaperPreview(
            config: renderConfig,
            placement: $placement,
            textPlacement: $textPlacement,
            dragMode: .locked(dragTarget)
        )
            .frame(maxWidth: .infinity)
    }

    private var previewMaxWidth: CGFloat {
        renderConfig.outputSize.width > renderConfig.outputSize.height ? 520 : 430
    }

    @ViewBuilder
    private var contentLayout: some View {
#if os(iOS)
        VStack(alignment: .center, spacing: 18) {
            wallpaperPreview
            wallpaperControls
        }
#else
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 18) {
                wallpaperPreview
                wallpaperControls
            }

            VStack(alignment: .leading, spacing: 18) {
                wallpaperPreview
                wallpaperControls
            }
        }
#endif
    }

    private var wallpaperControls: some View {
        WallpaperControlPanel(
            selectedSymbol: $selectedSymbol,
            selectedStyle: $selectedStyle,
            placement: $placement,
            textPlacement: $textPlacement,
            textScale: $textScale,
            dragTarget: $dragTarget,
            backgroundSource: $backgroundSource,
            backgroundBlurRadius: $backgroundBlurRadius,
            showsSymbolBackdrop: $showsSymbolBackdrop,
            showsText: $showsText,
            outputSizeDescription: WallpaperDevice.outputSizeDescription,
            exportState: exportState,
            exportedURL: exportedURL,
            exportAction: exportWallpaper,
            setDesktopWallpaperAction: setDesktopWallpaper,
            showsTouchPreview: showsWallpaperTouchPreview
        )
#if os(iOS)
        .frame(maxWidth: .infinity)
#else
        .frame(maxWidth: 420)
#endif
    }

    private var showsWallpaperTouchPreview: Bool {
#if os(iOS)
        true
#else
        false
#endif
    }

    private func exportWallpaper() {
        guard !exportState.isWorking else { return }
        exportState = .working

        Task {
            do {
                let result = try await WallpaperExportService.renderSaveAndPrepareShare(config: renderConfig)
                exportedURL = result.fileURL
                exportState = .success(WallpaperDevice.successMessage)
            } catch {
                exportState = .failure(error.localizedDescription)
            }
        }
    }

    private func setDesktopWallpaper() {
#if os(macOS)
        guard !exportState.isWorking else { return }
        exportState = .working

        Task {
            do {
                let result = try await WallpaperExportService.renderAndSetDesktopWallpaper(config: renderConfig)
                exportedURL = result.fileURL
                exportState = .success("已设为当前桌面壁纸。")
            } catch {
                exportState = .failure(error.localizedDescription)
            }
        }
#endif
    }
}

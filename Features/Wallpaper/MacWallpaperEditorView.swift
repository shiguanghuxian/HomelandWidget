import SwiftUI

#if os(macOS)
struct MacWallpaperEditorView: View {
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    @Binding var textScale: CGFloat
    @Binding var backgroundSource: WallpaperBackgroundSource
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @Binding var showsText: Bool
    let onClose: () -> Void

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
        VStack(spacing: 0) {
            header
            Divider()

            HStack(spacing: 0) {
                previewPane

                Divider()

                inspectorPane
            }
        }
        .navigationTitle("壁纸编辑")
        .onChange(of: selectedSymbol) { invalidateExport() }
        .onChange(of: selectedStyle) { invalidateExport() }
        .onChange(of: placement) { invalidateExport() }
        .onChange(of: textPlacement) { invalidateExport() }
        .onChange(of: textScale) { invalidateExport() }
        .onChange(of: backgroundSource) { invalidateExport() }
        .onChange(of: backgroundBlurRadius) { invalidateExport() }
        .onChange(of: showsSymbolBackdrop) { invalidateExport() }
        .onChange(of: showsText) { invalidateExport() }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                onClose()
            } label: {
                Label("返回素材库", systemImage: "chevron.left")
            }
            .buttonStyle(.bordered)

            VStack(alignment: .leading, spacing: 3) {
                Text(asset.title)
                    .font(.title3.weight(.semibold))
                    .lineLimit(1)
                Text("\(asset.style.title) · \(WallpaperDevice.outputSizeDescription)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 12)

            Label(showsText ? "文字可拖动" : "主体可拖动", systemImage: showsText ? "text.cursor" : "hand.draw")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var previewPane: some View {
        GeometryReader { proxy in
            let size = previewSize(in: proxy.size)

            VStack(spacing: 14) {
                InteractiveWallpaperPreview(
                    config: renderConfig,
                    placement: $placement,
                    textPlacement: $textPlacement,
                    dragMode: .locked(dragTarget)
                )
                .frame(width: size.width, height: size.height)

                Text(dragTarget == .text ? "当前拖动对象：文字" : "当前拖动对象：主体")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.secondary.opacity(0.05))
    }

    private var inspectorPane: some View {
        ScrollView {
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
                showsTouchPreview: false
            )
            .padding(18)
        }
        .frame(width: 420)
        .background(.regularMaterial)
    }

    private func previewSize(in container: CGSize) -> CGSize {
        let availableWidth = max(container.width - 56, 1)
        let availableHeight = max(container.height - 80, 1)
        let aspectRatio = max(renderConfig.outputSize.width / renderConfig.outputSize.height, 0.01)
        let width = min(availableWidth, availableHeight * aspectRatio)
        return CGSize(width: width, height: width / aspectRatio)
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
    }

    private func invalidateExport() {
        guard exportedURL != nil || exportState != .idle else { return }
        exportedURL = nil
        exportState = .idle
    }
}
#endif

import SwiftUI

#if os(iOS)
struct WallpaperEditorView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedSymbol: HomelandSymbol
    @Binding var selectedStyle: VisualStyle
    @Binding var placement: WallpaperPlacement
    @Binding var textPlacement: WallpaperTextPlacement
    @Binding var textScale: CGFloat
    @Binding var backgroundSource: WallpaperBackgroundSource
    @Binding var backgroundBlurRadius: CGFloat
    @Binding var showsSymbolBackdrop: Bool
    @Binding var showsText: Bool
    @State private var selectedTool: WallpaperEditorTool = .subject
    @State private var drawerState: WallpaperEditorDrawerState = .collapsed
    @State private var pendingReset: WallpaperEditorResetTarget?
    @State private var textContent = HomelandWidgetTextContent.make(date: .now, showsMaoQuote: true)
    @State private var exportState: WallpaperExportState = .idle
    @State private var exportedURL: URL?

    private var asset: HomelandAsset {
        HomelandAssetCatalog.asset(symbol: selectedSymbol, style: selectedStyle)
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
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()

                WallpaperInteractiveCanvas(
                    config: renderConfig,
                    placement: $placement,
                    textPlacement: $textPlacement,
                    dragMode: canvasDragMode,
                    allowsDoubleTapReset: false
                )
                .ignoresSafeArea()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                editorChrome(availableHeight: geometry.size.height)
            }
        }
        .confirmationDialog(
            pendingReset?.confirmationTitle ?? "重置调整？",
            isPresented: resetConfirmationBinding,
            titleVisibility: .visible,
            presenting: pendingReset
        ) { target in
            Button(target.actionTitle, role: .destructive) {
                applyReset(target)
            }
            Button("取消", role: .cancel) {}
        } message: { target in
            Text(target.confirmationMessage)
        }
        .onAppear(perform: sanitizeWallpaperPlacementForEditing)
        .onChange(of: selectedSymbol) { _, _ in
            sanitizeWallpaperPlacementForEditing()
            invalidateExport()
        }
        .onChange(of: selectedStyle) { _, _ in invalidateExport() }
        .onChange(of: backgroundSource) { _, _ in invalidateExport() }
        .onChange(of: placement) { _, _ in invalidateExport() }
        .onChange(of: textPlacement) { _, _ in invalidateExport() }
        .onChange(of: textScale) { _, _ in invalidateExport() }
        .onChange(of: backgroundBlurRadius) { _, _ in invalidateExport() }
        .onChange(of: showsSymbolBackdrop) { _, _ in invalidateExport() }
        .onChange(of: showsText) { _, _ in invalidateExport() }
    }

    private func editorChrome(availableHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            MobileWallpaperEditorToolbar(
                title: asset.title,
                subtitle: asset.style.title,
                interaction: currentCanvasInteraction,
                dismissAction: dismiss.callAsFunction
            )
            .padding(.horizontal, MobileWallpaperEditorMetrics.screenHorizontalPadding)
            .padding(.top, MobileWallpaperEditorMetrics.topPadding)

            ExportStatusView(state: exportState, presentation: .banner)
                .padding(.horizontal, MobileWallpaperEditorMetrics.screenHorizontalPadding)
                .padding(.top, MobileWallpaperEditorMetrics.statusSpacing)

            Spacer(minLength: MobileWallpaperEditorMetrics.canvasMinimumGap)

            MobileWallpaperBottomDrawer(
                selectedTool: $selectedTool,
                drawerState: $drawerState,
                selectedSymbol: $selectedSymbol,
                selectedStyle: $selectedStyle,
                placement: $placement,
                textPlacement: $textPlacement,
                textScale: $textScale,
                backgroundSource: $backgroundSource,
                backgroundBlurRadius: $backgroundBlurRadius,
                showsSymbolBackdrop: $showsSymbolBackdrop,
                showsText: $showsText,
                outputSizeDescription: WallpaperDevice.outputSizeDescription,
                exportState: exportState,
                exportedURL: exportedURL,
                availableHeight: availableHeight,
                requestReset: requestReset,
                exportAction: exportWallpaper
            )
            .disabled(exportState.isWorking)
            .padding(.horizontal, MobileWallpaperEditorMetrics.screenHorizontalPadding)
            .padding(.bottom, MobileWallpaperEditorMetrics.bottomPadding)
        }
    }

    private var canvasDragMode: WallpaperCanvasDragMode {
        if exportState.isWorking {
            return .disabled
        }

        switch selectedTool {
        case .subject:
            return .locked(.subject)
        case .text:
            return showsText ? .locked(.text) : .disabled
        case .materials, .background, .export:
            return .disabled
        }
    }

    private var currentCanvasInteraction: MobileWallpaperCanvasInteraction {
        exportState.isWorking ? .preview : selectedTool.canvasInteraction(showsText: showsText)
    }

    private var resetConfirmationBinding: Binding<Bool> {
        Binding(
            get: { pendingReset != nil },
            set: { isPresented in
                if !isPresented {
                    pendingReset = nil
                }
            }
        )
    }

    private func requestReset(_ target: WallpaperEditorResetTarget) {
        pendingReset = target
    }

    private func applyReset(_ target: WallpaperEditorResetTarget) {
        let animation: Animation? = reduceMotion ? nil : .snappy(duration: 0.2)
        withAnimation(animation) {
            switch target {
            case .subject:
                placement = .default
            case .text:
                textPlacement = .default
                textScale = WallpaperRenderConfig.defaultTextScale
            }
        }
        pendingReset = nil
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

    private func invalidateExport() {
        guard !exportState.isWorking else { return }
        guard exportedURL != nil || exportState != .idle else { return }
        exportedURL = nil
        exportState = .idle
    }

    private func sanitizeWallpaperPlacementForEditing() {
        let scaleRange = WallpaperDevice.subjectScaleRange
        let clampedScale = min(scaleRange.upperBound, max(scaleRange.lowerBound, Double(placement.subjectScale)))
        guard Double(placement.subjectScale) != clampedScale else { return }
        placement.subjectScale = CGFloat(clampedScale)
    }
}
#endif

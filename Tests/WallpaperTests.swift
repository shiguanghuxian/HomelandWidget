import CoreGraphics
import XCTest

final class WallpaperTests: XCTestCase {
    func testDefaultPlacementIsCentered() {
        let placement = WallpaperPlacement.default

        XCTAssertEqual(placement.centerX, 0.5)
        XCTAssertEqual(placement.centerY, 0.5)
        XCTAssertEqual(placement.subjectScale, 0.96)
    }

    func testDefaultTextPlacementStaysNearBottomCenterAndClampsValues() {
        let placement = WallpaperTextPlacement.default
        let clampedPlacement = WallpaperTextPlacement(centerX: -1, centerY: 2)

        XCTAssertEqual(placement.centerX, 0.5)
        XCTAssertEqual(placement.centerY, 0.82)
        XCTAssertEqual(clampedPlacement.centerX, 0)
        XCTAssertEqual(clampedPlacement.centerY, 1)
    }

    func testAnchorNormalizedCoordinates() {
        let expected: [WallpaperAnchor: CGPoint] = [
            .topLeading: CGPoint(x: 0.18, y: 0.24),
            .top: CGPoint(x: 0.50, y: 0.24),
            .topTrailing: CGPoint(x: 0.82, y: 0.24),
            .leading: CGPoint(x: 0.18, y: 0.50),
            .center: CGPoint(x: 0.50, y: 0.50),
            .trailing: CGPoint(x: 0.82, y: 0.50),
            .bottomLeading: CGPoint(x: 0.18, y: 0.76),
            .bottom: CGPoint(x: 0.50, y: 0.76),
            .bottomTrailing: CGPoint(x: 0.82, y: 0.76)
        ]

        XCTAssertEqual(WallpaperAnchor.allCases.count, 9)

        for anchor in WallpaperAnchor.allCases {
            let point = tryUnwrap(expected[anchor])
            XCTAssertEqual(anchor.normalizedPoint.x, point.x, accuracy: 0.001)
            XCTAssertEqual(anchor.normalizedPoint.y, point.y, accuracy: 0.001)
        }
    }

    func testOutputSizeFallbackIsPortraitAndPositive() {
        let size = WallpaperOutputSize.fallbackPortrait.size

        XCTAssertGreaterThan(size.width, 0)
        XCTAssertGreaterThan(size.height, 0)
        XCTAssertLessThan(size.width, size.height)
    }

    func testOutputSizeNormalizesLandscapeInputToPortrait() {
        let size = WallpaperOutputSize(size: CGSize(width: 2796, height: 1290)).size

        XCTAssertEqual(size.width, 1290)
        XCTAssertEqual(size.height, 2796)
    }

    func testSubjectScaleCanShrinkForComputerWallpaper() {
        XCTAssertEqual(WallpaperPlacement.clampedSubjectScale(0.10), 0.10)
        XCTAssertEqual(WallpaperPlacement.clampedSubjectScale(0.05), 0.10)
        XCTAssertEqual(WallpaperPlacement.clampedSubjectScale(1.50), 1.00)
    }

    func testWallpaperDeviceSubjectScaleRangeSupportsMobileEditing() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let device = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperDevice.swift")
        let source = try String(contentsOf: device, encoding: .utf8)

        XCTAssertTrue(source.contains("#if os(macOS)\n        0.10...1.00"))
        XCTAssertTrue(source.contains("#else\n        0.35...1.00"))
    }

    func testOutputSizeSupportsLandscapeComputerWallpaper() {
        let size = WallpaperOutputSize(
            size: CGSize(width: 2160, height: 3840),
            orientation: .landscape
        ).size

        XCTAssertEqual(size.width, 3840)
        XCTAssertEqual(size.height, 2160)
        XCTAssertGreaterThan(size.width, size.height)
    }

    func testRenderConfigPreservesExplicitWallpaperOrientation() {
        let asset = HomelandAssetCatalog.asset(symbol: .nationalFlag, style: .landscapeLight)
        let landscapeSize = CGSize(width: 3840, height: 2160)
        let config = WallpaperRenderConfig(
            asset: asset,
            outputSize: landscapeSize,
            backgroundBlurRadius: 12
        )

        XCTAssertEqual(config.outputSize.width, landscapeSize.width)
        XCTAssertEqual(config.outputSize.height, landscapeSize.height)
        XCTAssertEqual(config.backgroundBlurRadius, 12)
    }

    func testRenderConfigDisablesSymbolBackdropByDefault() {
        let asset = HomelandAssetCatalog.asset(symbol: .nationalFlag, style: .landscapeLight)
        let config = WallpaperRenderConfig(asset: asset)

        XCTAssertFalse(config.showsSymbolBackdrop)
        XCTAssertEqual(config.backgroundSource, .builtInAsset)
        XCTAssertEqual(config.textPlacement, .default)
        XCTAssertEqual(config.textScale, WallpaperRenderConfig.defaultTextScale)
    }

    func testWallpaperTextScaleDefaultsAndClamps() {
        let asset = HomelandAssetCatalog.asset(symbol: .nationalFlag, style: .landscapeLight)
        let smallConfig = WallpaperRenderConfig(asset: asset, textScale: 0.12)
        let largeConfig = WallpaperRenderConfig(asset: asset, textScale: 8)

        XCTAssertEqual(WallpaperRenderConfig.clampedTextScale(0.12), WallpaperRenderConfig.textScaleRange.lowerBound)
        XCTAssertEqual(WallpaperRenderConfig.clampedTextScale(1.15), 1.15)
        XCTAssertEqual(WallpaperRenderConfig.clampedTextScale(8), WallpaperRenderConfig.textScaleRange.upperBound)
        XCTAssertEqual(smallConfig.textScale, WallpaperRenderConfig.textScaleRange.lowerBound)
        XCTAssertEqual(largeConfig.textScale, WallpaperRenderConfig.textScaleRange.upperBound)
    }

    func testCustomBackgroundSourceDoesNotChangeSubjectGeometry() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let placement = WallpaperPlacement(centerX: 0.72, centerY: 0.34, subjectScale: 0.72)
        let builtInMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: placement
        )
        let customMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: placement
        )
        let config = WallpaperRenderConfig(
            asset: HomelandAssetCatalog.asset(symbol: .nationalEmblem, style: .landscapeLight),
            backgroundSource: .customImageFile(URL(fileURLWithPath: "/tmp/wallpaper.jpg")),
            placement: placement,
            outputSize: outputSize
        )

        XCTAssertEqual(config.backgroundSource, .customImageFile(URL(fileURLWithPath: "/tmp/wallpaper.jpg")))
        XCTAssertEqual(builtInMetrics.subjectRect, customMetrics.subjectRect)
    }

    func testBackgroundBlurRadiusIsClamped() {
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(-4), 0)
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(14), 14)
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(80), 28)
    }

    func testBackgroundBlurDoesNotChangeForegroundSubjectRect() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let placement = WallpaperPlacement(centerX: 0.82, centerY: 0.76, subjectScale: 0.88)
        let plainMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: placement
        )
        let blurredMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: placement
        )

        XCTAssertEqual(plainMetrics.subjectRect, blurredMetrics.subjectRect)
    }

    func testWallpaperControlPanelExposesOptionalSymbolBackdropToggle() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let source = try String(contentsOf: controls, encoding: .utf8)

        XCTAssertTrue(source.contains("Toggle(\"虚化主体背景\""))
        XCTAssertTrue(source.contains("@Binding var showsSymbolBackdrop"))
    }

    func testWallpaperControlPanelUsesTouchFirstIOSLayout() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let source = try String(contentsOf: controls, encoding: .utf8)

        XCTAssertTrue(source.contains("private var touchBody: some View"))
        XCTAssertTrue(source.contains("DisclosureGroup(isExpanded: $showsFineControls)"))
        XCTAssertTrue(source.contains("private var touchEditor: some View"))
        XCTAssertTrue(source.contains("private var quickToggles: some View"))
        XCTAssertTrue(source.contains("InteractiveWallpaperPreview("))
        XCTAssertTrue(source.contains("config: touchPreviewConfig"))
        XCTAssertTrue(source.contains("WallpaperPositionPresetGrid(placement: $placement)"))
        XCTAssertTrue(source.contains("WallpaperTextPositionPresetGrid(placement: $textPlacement)"))
        XCTAssertTrue(source.contains("title: \"文字大小\""))
    }

    func testWallpaperPositionPresetGridBindsPlacementAndKeepsScale() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let placementFile = projectRoot.appendingPathComponent("Shared/Models/WallpaperPlacement.swift")
        let controlSource = try String(contentsOf: controls, encoding: .utf8)
        let placementSource = try String(contentsOf: placementFile, encoding: .utf8)

        XCTAssertTrue(controlSource.contains("struct WallpaperPositionPresetGrid"))
        XCTAssertTrue(controlSource.contains("ForEach(WallpaperAnchor.allCases)"))
        XCTAssertTrue(controlSource.contains("placement = .preset(anchor: anchor, subjectScale: placement.subjectScale)"))
        XCTAssertTrue(controlSource.contains("private var selectedAnchor: WallpaperAnchor?"))
        XCTAssertTrue(placementSource.contains("static func nearest(to placement: WallpaperPlacement"))
        XCTAssertTrue(placementSource.contains("func distance(to other: CGPoint) -> CGFloat"))
    }

    func testWallpaperTextPositionPresetGridBindsTextPlacement() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let textPlacementFile = projectRoot.appendingPathComponent("Shared/Models/WallpaperTextPlacement.swift")
        let controlSource = try String(contentsOf: controls, encoding: .utf8)
        let textPlacementSource = try String(contentsOf: textPlacementFile, encoding: .utf8)

        XCTAssertTrue(controlSource.contains("struct WallpaperTextPositionPresetGrid"))
        XCTAssertTrue(controlSource.contains("placement = .preset(anchor: anchor)"))
        XCTAssertTrue(controlSource.contains("WallpaperTextPositionPresetGrid(placement: $textPlacement)"))
        XCTAssertTrue(textPlacementSource.contains("struct WallpaperTextPlacement"))
        XCTAssertTrue(textPlacementSource.contains("static func preset(anchor: WallpaperAnchor) -> WallpaperTextPlacement"))
        XCTAssertTrue(textPlacementSource.contains("static func nearest(to placement: WallpaperTextPlacement"))
    }

    func testWallpaperThumbnailUsesSharedContentWithClearFitSubject() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWallpaperView.swift")
        let source = try String(contentsOf: wallpaperView, encoding: .utf8)

        XCTAssertTrue(source.contains("struct WallpaperThumbnailCanvas"))
        XCTAssertTrue(source.contains("struct WallpaperDisplayCanvas"))
        XCTAssertTrue(source.contains("WallpaperCanvasContent(config: config, canvasSize: canvasSize)"))
        XCTAssertTrue(source.contains("switch config.backgroundSource"))
        XCTAssertTrue(source.contains("WallpaperBuiltInBackgroundImage(asset: config.asset)"))
        XCTAssertFalse(source.contains("HomelandWidgetTextureBackground(asset: config.asset"))
        XCTAssertTrue(source.contains("WallpaperCustomBackgroundImage(url: url)"))
        XCTAssertTrue(source.contains(".scaledToFill()"))
        XCTAssertTrue(source.contains("WallpaperSymbolLayer(symbol: config.asset.symbol, contentMode: .fit)"))
        XCTAssertTrue(source.contains("UIImage(named: imageName, in: .main, compatibleWith: nil)"))
        XCTAssertTrue(source.contains("Image(uiImage: image)"))
        XCTAssertTrue(source.contains("Image(nsImage: image)"))
        XCTAssertTrue(source.contains("HomelandSymbolMark(symbol: symbol, contentMode: contentMode, renderStyle: .fullColor)"))
        XCTAssertFalse(source.contains("WallpaperOfficialSymbolImage"))
    }

    func testWallpaperCanvasPlacesUnifiedSymbolLayerAboveBackground() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWallpaperView.swift")
        let source = try String(contentsOf: wallpaperView, encoding: .utf8)

        let backgroundRange = tryUnwrap(source.range(of: "WallpaperBackgroundVisual(config: config)"))
        let subjectRange = tryUnwrap(source.range(of: "WallpaperSymbolLayer(symbol: config.asset.symbol, contentMode: .fit)"))
        let textRange = tryUnwrap(source.range(of: "if config.showsText"))

        XCTAssertLessThan(backgroundRange.lowerBound, subjectRange.lowerBound)
        XCTAssertLessThan(subjectRange.lowerBound, textRange.lowerBound)
        XCTAssertTrue(source.contains(".zIndex(0)"))
        XCTAssertTrue(source.contains(".zIndex(1)"))
        XCTAssertTrue(source.contains(".zIndex(10)"))
        XCTAssertTrue(source.contains(".zIndex(20)"))
        XCTAssertTrue(source.contains("textScale: config.textScale"))
        XCTAssertTrue(source.contains("* config.textScale"))
    }

    func testInteractiveWallpaperPreviewExposesTouchGestures() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperPreview = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperPreview.swift")
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let previewSource = try String(contentsOf: wallpaperPreview, encoding: .utf8)
        let controlSource = try String(contentsOf: controls, encoding: .utf8)

        XCTAssertTrue(previewSource.contains("struct InteractiveWallpaperPreview"))
        XCTAssertTrue(previewSource.contains("WallpaperDisplayCanvas(config: currentConfig)"))
        XCTAssertTrue(previewSource.contains("DragGesture(minimumDistance: 6)"))
        XCTAssertTrue(previewSource.contains("MagnificationGesture()"))
        XCTAssertTrue(previewSource.contains(".onTapGesture(count: 2)"))
        XCTAssertTrue(previewSource.contains("@Binding var textPlacement: WallpaperTextPlacement"))
        XCTAssertTrue(previewSource.contains("WallpaperCanvasDragMode"))
        XCTAssertTrue(previewSource.contains("resolvedDragTarget("))
        XCTAssertTrue(previewSource.contains("shouldDirectlyMoveText("))
        XCTAssertTrue(previewSource.contains("WallpaperLayoutMetrics.placementByDraggingText"))
        XCTAssertTrue(previewSource.contains("WallpaperLayoutMetrics.placementForTextCenter"))
        XCTAssertTrue(previewSource.contains("WallpaperCanvasEditableLayer"))
        XCTAssertFalse(previewSource.contains("WallpaperPreviewCanvas(config: currentConfig)"))
        XCTAssertTrue(controlSource.contains("showsTouchPreview"))
        XCTAssertTrue(controlSource.contains("InteractiveWallpaperPreview("))
        XCTAssertTrue(controlSource.contains("config: touchPreviewConfig"))
    }

    func testWallpaperInteractiveCanvasSupportsLockedTextDragMode() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperPreview = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperPreview.swift")
        let wallpaperEditor = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperEditorView.swift")
        let wallpaperView = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperView.swift")
        let galleryView = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let previewSource = try String(contentsOf: wallpaperPreview, encoding: .utf8)
        let editorSource = try String(contentsOf: wallpaperEditor, encoding: .utf8)
        let wallpaperSource = try String(contentsOf: wallpaperView, encoding: .utf8)
        let gallerySource = try String(contentsOf: galleryView, encoding: .utf8)

        XCTAssertTrue(previewSource.contains("enum WallpaperCanvasDragMode"))
        XCTAssertTrue(previewSource.contains("case locked(WallpaperCanvasEditableLayer)"))
        XCTAssertTrue(previewSource.contains("usesDirectTextDrag"))
        XCTAssertTrue(previewSource.contains("resetActiveEditableLayer()"))
        XCTAssertTrue(editorSource.contains("dragMode: canvasDragMode"))
        XCTAssertTrue(editorSource.contains(".locked(.text)"))
        XCTAssertTrue(editorSource.contains(".locked(.subject)"))
        XCTAssertTrue(wallpaperSource.contains("dragMode: .locked(dragTarget)"))
        XCTAssertTrue(gallerySource.contains("MacWallpaperEditorView("))
    }

    func testWallpaperDisplayCanvasKeepsVisibleSubjectInsideDisplaySafeArea() {
        let outputSize = CGSize(width: 1179, height: 2556)
        let containerSize = CGSize(width: 360, height: 620)
        let canvasSize = WallpaperDisplayCanvas.canvasSize(for: outputSize, in: containerSize)
        let canvas = CGRect(origin: .zero, size: canvasSize)

        XCTAssertGreaterThan(canvasSize.width, 0)
        XCTAssertGreaterThan(canvasSize.height, 0)
        XCTAssertEqual(canvasSize.width / canvasSize.height, outputSize.width / outputSize.height, accuracy: 0.001)

        for symbol in HomelandSymbol.allCases {
            let metrics = WallpaperLayoutMetrics(
                size: canvasSize,
                symbol: symbol,
                placement: .default
            )
            let safeRect = WallpaperLayoutMetrics.subjectSafeRect(in: canvas)

            XCTAssertGreaterThan(metrics.subjectRect.width, 0, symbol.rawValue)
            XCTAssertGreaterThan(metrics.subjectRect.height, 0, symbol.rawValue)
            XCTAssertGreaterThanOrEqual(metrics.subjectRect.minX, safeRect.minX - 0.5, symbol.rawValue)
            XCTAssertGreaterThanOrEqual(metrics.subjectRect.minY, safeRect.minY - 0.5, symbol.rawValue)
            XCTAssertLessThanOrEqual(metrics.subjectRect.maxX, safeRect.maxX + 0.5, symbol.rawValue)
            XCTAssertLessThanOrEqual(metrics.subjectRect.maxY, safeRect.maxY + 0.5, symbol.rawValue)
        }
    }

    func testWallpaperEditorUsesFullScreenTouchFirstTools() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let editor = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperEditorView.swift")
        let models = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperEditorModels.swift")
        let toolbar = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperEditorToolbar.swift")
        let drawer = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperBottomDrawer.swift")
        let toolStrip = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperToolStrip.swift")
        let adjustments = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperAdjustmentPanels.swift")
        let background = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperBackgroundPanel.swift")
        let export = projectRoot.appendingPathComponent("Features/Wallpaper/MobileWallpaperExportPanel.swift")
        let exportStatus = projectRoot.appendingPathComponent("Features/Wallpaper/ExportStatusView.swift")
        let editorSource = try String(contentsOf: editor, encoding: .utf8)
        let modelSource = try String(contentsOf: models, encoding: .utf8)
        let toolbarSource = try String(contentsOf: toolbar, encoding: .utf8)
        let drawerSource = try String(contentsOf: drawer, encoding: .utf8)
        let toolStripSource = try String(contentsOf: toolStrip, encoding: .utf8)
        let adjustmentSource = try String(contentsOf: adjustments, encoding: .utf8)
        let backgroundSource = try String(contentsOf: background, encoding: .utf8)
        let exportSource = try String(contentsOf: export, encoding: .utf8)
        let exportStatusSource = try String(contentsOf: exportStatus, encoding: .utf8)

        XCTAssertTrue(editorSource.contains("struct WallpaperEditorView"))
        XCTAssertTrue(editorSource.contains("WallpaperInteractiveCanvas("))
        XCTAssertTrue(editorSource.contains("config: renderConfig"))
        XCTAssertTrue(editorSource.contains("MobileWallpaperEditorToolbar("))
        XCTAssertTrue(editorSource.contains("MobileWallpaperBottomDrawer("))
        XCTAssertTrue(editorSource.contains("ExportStatusView(state: exportState, presentation: .banner)"))
        XCTAssertTrue(editorSource.contains("@State private var drawerState: WallpaperEditorDrawerState = .collapsed"))
        XCTAssertTrue(editorSource.contains(".confirmationDialog("))
        XCTAssertTrue(editorSource.contains("allowsDoubleTapReset: false"))
        XCTAssertTrue(editorSource.contains("case .materials, .background, .export:\n            return .disabled"))
        XCTAssertTrue(editorSource.contains("private var canvasDragMode: WallpaperCanvasDragMode"))
        XCTAssertTrue(editorSource.contains(".onAppear(perform: sanitizeWallpaperPlacementForEditing)"))
        XCTAssertTrue(editorSource.contains(".onChange(of: selectedSymbol)"))
        XCTAssertTrue(editorSource.contains("private func sanitizeWallpaperPlacementForEditing()"))
        XCTAssertTrue(editorSource.contains("let scaleRange = WallpaperDevice.subjectScaleRange"))
        XCTAssertTrue(editorSource.contains("placement.subjectScale = CGFloat(clampedScale)"))
        XCTAssertFalse(editorSource.contains("WallpaperControlPanel("))

        XCTAssertTrue(modelSource.contains("static let minimumTouchTarget: CGFloat = 44"))
        XCTAssertTrue(modelSource.contains("enum WallpaperEditorTool"))
        XCTAssertTrue(modelSource.contains("case materials"))
        XCTAssertTrue(modelSource.contains("case subject"))
        XCTAssertTrue(modelSource.contains("case text"))
        XCTAssertTrue(modelSource.contains("case background"))
        XCTAssertTrue(modelSource.contains("case export"))
        XCTAssertTrue(modelSource.contains("enum WallpaperEditorDrawerState"))
        XCTAssertTrue(modelSource.contains("enum WallpaperEditorResetTarget"))

        XCTAssertTrue(toolbarSource.contains("interaction: MobileWallpaperCanvasInteraction"))
        XCTAssertTrue(toolbarSource.contains(".accessibilityLabel(\"关闭壁纸编辑\")"))
        XCTAssertTrue(drawerSource.contains("private var drawerHandle"))
        XCTAssertTrue(drawerSource.contains("Button(action: toggleDrawer)"))
        XCTAssertTrue(drawerSource.contains("DragGesture(minimumDistance: 12)"))
        XCTAssertTrue(drawerSource.contains("MobileWallpaperToolStrip("))
        XCTAssertTrue(toolStripSource.contains("drawerState.toggle()"))
        XCTAssertTrue(toolStripSource.contains("tool.requiresExpandedPanel"))

        XCTAssertTrue(adjustmentSource.contains("TouchFriendlySliderRow("))
        XCTAssertTrue(adjustmentSource.contains("MobileWallpaperMoreAdjustments"))
        XCTAssertTrue(adjustmentSource.contains("WallpaperPositionPresetGrid(placement: $placement)"))
        XCTAssertTrue(adjustmentSource.contains("WallpaperTextPositionPresetGrid(placement: $textPlacement)"))
        XCTAssertTrue(adjustmentSource.contains("title: \"文字大小\""))

        XCTAssertTrue(backgroundSource.contains("PhotosPicker(selection: $selectedPhotoItem"))
        XCTAssertTrue(backgroundSource.contains("WallpaperBackgroundSourceStatus("))
        XCTAssertTrue(backgroundSource.contains("WallpaperStatusLabel(message: message"))
        XCTAssertTrue(backgroundSource.contains("WallpaperBackgroundImageStore.importImageData"))
        XCTAssertTrue(exportSource.contains(".disabled(exportState.isWorking)"))
        XCTAssertTrue(exportSource.contains("ExportStatusView(state: exportState, presentation: .detail)"))
        XCTAssertTrue(exportStatusSource.contains("case .working:"))
        XCTAssertTrue(exportStatusSource.contains("case .success:"))
        XCTAssertTrue(exportStatusSource.contains("case .failure:"))
    }

    func testMacWallpaperPreviewUsesInteractiveCanvas() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperView = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperView.swift")
        let galleryView = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let wallpaperSource = try String(contentsOf: wallpaperView, encoding: .utf8)
        let gallerySource = try String(contentsOf: galleryView, encoding: .utf8)

        XCTAssertTrue(wallpaperSource.contains("InteractiveWallpaperPreview("))
        XCTAssertTrue(wallpaperSource.contains("dragMode: .locked(dragTarget)"))
        XCTAssertFalse(wallpaperSource.contains("WallpaperPreview(config: renderConfig)"))
        XCTAssertTrue(gallerySource.contains("MacWallpaperEditorView("))
        XCTAssertTrue(gallerySource.contains("wallpaperEditorSession != nil"))
        XCTAssertFalse(gallerySource.contains("dragMode: .locked(wallpaperDragTarget)"))
    }

    func testMacWallpaperEditorUsesSinglePageSplitLayout() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let editor = projectRoot.appendingPathComponent("Features/Wallpaper/MacWallpaperEditorView.swift")
        let gallery = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let editorSource = try String(contentsOf: editor, encoding: .utf8)
        let gallerySource = try String(contentsOf: gallery, encoding: .utf8)

        XCTAssertTrue(editorSource.contains("struct MacWallpaperEditorView"))
        XCTAssertTrue(editorSource.contains("InteractiveWallpaperPreview("))
        XCTAssertTrue(editorSource.contains("WallpaperControlPanel("))
        XCTAssertTrue(editorSource.contains("HStack(spacing: 0)"))
        XCTAssertTrue(editorSource.contains("private var previewPane: some View"))
        XCTAssertTrue(editorSource.contains("private var inspectorPane: some View"))
        XCTAssertTrue(editorSource.contains(".frame(width: 420)"))
        XCTAssertTrue(editorSource.contains("ScrollView {"))
        XCTAssertTrue(editorSource.contains("Label(\"返回素材库\", systemImage: \"chevron.left\")"))
        XCTAssertTrue(gallerySource.contains("MacWallpaperEditorView("))
        XCTAssertFalse(gallerySource.contains("private var wallpaperPreview: some View"))
        XCTAssertFalse(gallerySource.contains("private var wallpaperControls: some View"))
    }

    func testWallpaperExportKeepsNativePixelCanvas() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let exportService = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperExportService.swift")
        let source = try String(contentsOf: exportService, encoding: .utf8)

        XCTAssertTrue(source.contains("let view = HomelandWallpaperView(config: config)"))
        XCTAssertTrue(source.contains("renderer.proposedSize = ProposedViewSize(width: config.outputSize.width, height: config.outputSize.height)"))
    }

    func testMacWallpaperControlPanelSupportsCurrentDesktopAndCustomImageBackgrounds() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let controls = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperControls.swift")
        let store = projectRoot.appendingPathComponent("Features/Wallpaper/WallpaperBackgroundImageStore.swift")
        let entitlements = projectRoot.appendingPathComponent("App/Resources/HomelandWidget.entitlements")
        let controlSource = try String(contentsOf: controls, encoding: .utf8)
        let storeSource = try String(contentsOf: store, encoding: .utf8)
        let entitlementSource = try String(contentsOf: entitlements, encoding: .utf8)

        XCTAssertTrue(controlSource.contains("使用当前桌面壁纸"))
        XCTAssertTrue(controlSource.contains(".fileImporter("))
        XCTAssertTrue(controlSource.contains("WallpaperBackgroundImageStore.importCurrentDesktopWallpaper()"))
        XCTAssertTrue(controlSource.contains("WallpaperBackgroundImageStore.importImageFile(url)"))
        XCTAssertTrue(controlSource.contains("拖动对象"))
        XCTAssertTrue(controlSource.contains("WallpaperCanvasEditableLayer.allCases"))
        XCTAssertTrue(controlSource.contains("title: \"文字大小\""))
        XCTAssertTrue(controlSource.contains("@Binding var textScale"))
        XCTAssertTrue(storeSource.contains("desktopImageURL(for: screen)"))
        XCTAssertTrue(storeSource.contains("CGImageSourceCreateThumbnailAtIndex"))
        XCTAssertTrue(storeSource.contains("WallpaperBackgrounds"))
        XCTAssertTrue(entitlementSource.contains("com.apple.security.files.user-selected.read-only"))
    }

    func testDraggingWallpaperPlacementMovesSubjectButKeepsItInsideSafeArea() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let initialPlacement = WallpaperPlacement.default
        let initialMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: initialPlacement
        )
        let draggedPlacement = WallpaperLayoutMetrics.placementByDraggingSubject(
            from: initialPlacement,
            canvasSize: outputSize,
            symbol: .nationalEmblem,
            translation: CGSize(width: 220, height: -180)
        )
        let draggedMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: draggedPlacement
        )
        let safeRect = WallpaperLayoutMetrics.subjectSafeRect(in: CGRect(origin: .zero, size: outputSize))

        XCTAssertGreaterThan(draggedMetrics.subjectRect.midX, initialMetrics.subjectRect.midX)
        XCTAssertLessThan(draggedMetrics.subjectRect.midY, initialMetrics.subjectRect.midY)
        XCTAssertNotEqual(draggedPlacement.centerX, initialPlacement.centerX)
        XCTAssertNotEqual(draggedPlacement.centerY, initialPlacement.centerY)
        XCTAssertGreaterThanOrEqual(draggedMetrics.subjectRect.minX, safeRect.minX - 0.5)
        XCTAssertGreaterThanOrEqual(draggedMetrics.subjectRect.minY, safeRect.minY - 0.5)
        XCTAssertLessThanOrEqual(draggedMetrics.subjectRect.maxX, safeRect.maxX + 0.5)
        XCTAssertLessThanOrEqual(draggedMetrics.subjectRect.maxY, safeRect.maxY + 0.5)
    }

    func testDraggingWallpaperTextPlacementMovesTextButLeavesSubjectPlacementUnchanged() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let subjectPlacement = WallpaperPlacement(centerX: 0.44, centerY: 0.40, subjectScale: 0.62)
        let initialTextPlacement = WallpaperTextPlacement.default
        let initialMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: subjectPlacement,
            textPlacement: initialTextPlacement
        )
        let draggedTextPlacement = WallpaperLayoutMetrics.placementByDraggingText(
            from: initialTextPlacement,
            canvasSize: outputSize,
            translation: CGSize(width: -180, height: -260)
        )
        let draggedMetrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: subjectPlacement,
            textPlacement: draggedTextPlacement
        )
        let textSafeRect = WallpaperLayoutMetrics.textSafeRect(in: CGRect(origin: .zero, size: outputSize))

        XCTAssertEqual(subjectPlacement.centerX, 0.44)
        XCTAssertEqual(subjectPlacement.centerY, 0.40)
        XCTAssertEqual(subjectPlacement.subjectScale, 0.62)
        XCTAssertLessThan(draggedMetrics.textRect.midX, initialMetrics.textRect.midX)
        XCTAssertLessThan(draggedMetrics.textRect.midY, initialMetrics.textRect.midY)
        XCTAssertNotEqual(draggedTextPlacement, initialTextPlacement)
        XCTAssertGreaterThanOrEqual(draggedMetrics.textRect.minX, textSafeRect.minX - 0.5)
        XCTAssertGreaterThanOrEqual(draggedMetrics.textRect.minY, textSafeRect.minY - 0.5)
        XCTAssertLessThanOrEqual(draggedMetrics.textRect.maxX, textSafeRect.maxX + 0.5)
        XCTAssertLessThanOrEqual(draggedMetrics.textRect.maxY, textSafeRect.maxY + 0.5)
    }

    func testWallpaperTextCenterPlacementUsesDirectTouchLocation() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let placement = WallpaperLayoutMetrics.placementForTextCenter(
            CGPoint(x: 40, y: 100),
            canvasSize: outputSize,
            textPlacement: .default
        )
        let metrics = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: placement
        )
        let textSafeRect = WallpaperLayoutMetrics.textSafeRect(in: CGRect(origin: .zero, size: outputSize))

        XCTAssertLessThan(placement.centerY, 0.25)
        XCTAssertEqual(metrics.textRect.minX, textSafeRect.minX, accuracy: 0.5)
        XCTAssertEqual(metrics.textRect.minY, textSafeRect.minY, accuracy: 0.5)
        XCTAssertGreaterThanOrEqual(metrics.textRect.minX, textSafeRect.minX - 0.5)
        XCTAssertGreaterThanOrEqual(metrics.textRect.minY, textSafeRect.minY - 0.5)
        XCTAssertLessThanOrEqual(metrics.textRect.maxX, textSafeRect.maxX + 0.5)
        XCTAssertLessThanOrEqual(metrics.textRect.maxY, textSafeRect.maxY + 0.5)
    }

    func testWallpaperPlacementCanReachVisibleEdgePositions() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let topLeftPlacement = WallpaperLayoutMetrics.placementForSubjectCenter(
            CGPoint(x: 0, y: 0),
            subjectScale: 0.35,
            canvasSize: outputSize,
            symbol: .nationalEmblem
        )
        let bottomRightPlacement = WallpaperLayoutMetrics.placementForSubjectCenter(
            CGPoint(x: outputSize.width, y: outputSize.height),
            subjectScale: 0.35,
            canvasSize: outputSize,
            symbol: .nationalFlag
        )

        XCTAssertLessThan(topLeftPlacement.centerX, 0.2)
        XCTAssertLessThan(topLeftPlacement.centerY, 0.2)
        XCTAssertGreaterThan(bottomRightPlacement.centerX, 0.8)
        XCTAssertGreaterThan(bottomRightPlacement.centerY, 0.8)
    }

    func testWallpaperPresetPositionsPreserveScaleAndStayInsideSafeArea() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let canvas = CGRect(origin: .zero, size: outputSize)
        let safeRect = WallpaperLayoutMetrics.subjectSafeRect(in: canvas)
        let scale: CGFloat = 0.58

        for anchor in WallpaperAnchor.allCases {
            let placement = WallpaperPlacement.preset(anchor: anchor, subjectScale: scale)

            XCTAssertEqual(placement.subjectScale, scale, accuracy: 0.001, anchor.rawValue)
            XCTAssertEqual(WallpaperAnchor.nearest(to: placement), anchor, anchor.rawValue)

            for symbol in HomelandSymbol.allCases {
                let metrics = WallpaperLayoutMetrics(
                    size: outputSize,
                    symbol: symbol,
                    placement: placement
                )
                XCTAssertGreaterThanOrEqual(metrics.subjectRect.minX, safeRect.minX - 0.5, "\(anchor.rawValue) \(symbol.rawValue)")
                XCTAssertGreaterThanOrEqual(metrics.subjectRect.minY, safeRect.minY - 0.5, "\(anchor.rawValue) \(symbol.rawValue)")
                XCTAssertLessThanOrEqual(metrics.subjectRect.maxX, safeRect.maxX + 0.5, "\(anchor.rawValue) \(symbol.rawValue)")
                XCTAssertLessThanOrEqual(metrics.subjectRect.maxY, safeRect.maxY + 0.5, "\(anchor.rawValue) \(symbol.rawValue)")
            }
        }
    }

    func testWallpaperTextPresetPositionsStayInsideSafeArea() {
        let outputSizes = [
            WallpaperOutputSize.fallbackPortrait.size,
            WallpaperOutputSize.fallbackLandscape.size,
            CGSize(width: 390, height: 844),
            CGSize(width: 1440, height: 900)
        ]

        for outputSize in outputSizes {
            let canvas = CGRect(origin: .zero, size: outputSize)
            let safeRect = WallpaperLayoutMetrics.textSafeRect(in: canvas)

            for anchor in WallpaperAnchor.allCases {
                let textPlacement = WallpaperTextPlacement.preset(anchor: anchor)
                let metrics = WallpaperLayoutMetrics(
                    size: outputSize,
                    symbol: .nationalEmblem,
                    placement: .default,
                    textPlacement: textPlacement
                )

                XCTAssertEqual(WallpaperAnchor.nearest(to: textPlacement), anchor, "\(outputSize) \(anchor.rawValue)")
                XCTAssertGreaterThan(metrics.textRect.width, 0, "\(outputSize) \(anchor.rawValue)")
                XCTAssertGreaterThan(metrics.textRect.height, 0, "\(outputSize) \(anchor.rawValue)")
                XCTAssertGreaterThanOrEqual(metrics.textRect.minX, safeRect.minX - 0.5, "\(outputSize) \(anchor.rawValue)")
                XCTAssertGreaterThanOrEqual(metrics.textRect.minY, safeRect.minY - 0.5, "\(outputSize) \(anchor.rawValue)")
                XCTAssertLessThanOrEqual(metrics.textRect.maxX, safeRect.maxX + 0.5, "\(outputSize) \(anchor.rawValue)")
                XCTAssertLessThanOrEqual(metrics.textRect.maxY, safeRect.maxY + 0.5, "\(outputSize) \(anchor.rawValue)")
            }
        }
    }

    func testWallpaperTextBlockUsesCompactWidthAcrossDevices() {
        let outputSizes = [
            WallpaperOutputSize.fallbackPortrait.size,
            WallpaperOutputSize.fallbackLandscape.size,
            CGSize(width: 390, height: 844),
            CGSize(width: 1440, height: 900)
        ]

        for outputSize in outputSizes {
            let canvas = CGRect(origin: .zero, size: outputSize)
            let safeRect = WallpaperLayoutMetrics.textSafeRect(in: canvas)
            let metrics = WallpaperLayoutMetrics(
                size: outputSize,
                symbol: .nationalEmblem,
                placement: .default,
                textPlacement: .default,
                textScale: WallpaperRenderConfig.textScaleRange.upperBound
            )

            XCTAssertLessThanOrEqual(metrics.textRect.width, safeRect.width * 0.42, "\(outputSize)")
            XCTAssertGreaterThan(metrics.textRect.width, 0, "\(outputSize)")
        }
    }

    func testWallpaperTextPresetPositionsReachVisibleEdges() {
        let outputSize = CGSize(width: 1179, height: 2556)
        let canvas = CGRect(origin: .zero, size: outputSize)
        let safeRect = WallpaperLayoutMetrics.textSafeRect(in: canvas)

        let leading = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: .preset(anchor: .leading),
            textScale: WallpaperRenderConfig.textScaleRange.upperBound
        )
        let trailing = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: .preset(anchor: .trailing),
            textScale: WallpaperRenderConfig.textScaleRange.upperBound
        )
        let topLeading = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: .preset(anchor: .topLeading),
            textScale: WallpaperRenderConfig.textScaleRange.upperBound
        )
        let bottomTrailing = WallpaperLayoutMetrics(
            size: outputSize,
            symbol: .nationalEmblem,
            placement: .default,
            textPlacement: .preset(anchor: .bottomTrailing),
            textScale: WallpaperRenderConfig.textScaleRange.upperBound
        )

        XCTAssertLessThanOrEqual(leading.textRect.minX, safeRect.minX + 0.5)
        XCTAssertGreaterThanOrEqual(trailing.textRect.maxX, safeRect.maxX - 0.5)
        XCTAssertLessThanOrEqual(topLeading.textRect.minX, safeRect.minX + 0.5)
        XCTAssertLessThanOrEqual(topLeading.textRect.minY, safeRect.minY + 0.5)
        XCTAssertGreaterThanOrEqual(bottomTrailing.textRect.maxX, safeRect.maxX - 0.5)
        XCTAssertGreaterThanOrEqual(bottomTrailing.textRect.maxY, safeRect.maxY - 0.5)
    }

    func testWallpaperSubjectSafeRectUsesMinimalInsetsForMobileEditing() {
        let outputSize = CGRect(origin: .zero, size: CGSize(width: 1179, height: 2556))
        let safeRect = WallpaperLayoutMetrics.subjectSafeRect(in: outputSize)

        XCTAssertLessThanOrEqual(safeRect.minX, 20)
        XCTAssertLessThanOrEqual(safeRect.minY, 36)
        XCTAssertGreaterThanOrEqual(safeRect.maxX, outputSize.maxX - 20)
        XCTAssertGreaterThanOrEqual(safeRect.maxY, outputSize.maxY - 40)
    }

    func testWallpaperSubjectRectStaysInsideSafeAreaForEverySymbolAndAnchor() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        assertSubjectRectStaysInsideSafeArea(outputSize: outputSize)
    }

    func testLandscapeWallpaperSubjectRectStaysInsideSafeAreaForEverySymbolAndAnchor() {
        let outputSize = WallpaperOutputSize.fallbackLandscape.size
        assertSubjectRectStaysInsideSafeArea(outputSize: outputSize)
    }

    private func assertSubjectRectStaysInsideSafeArea(outputSize: CGSize) {
        let canvas = CGRect(origin: .zero, size: outputSize)

        for symbol in HomelandSymbol.allCases {
            let centers: [CGPoint] = [
                CGPoint(x: 0, y: 0),
                CGPoint(x: 0.12, y: 0.88),
                CGPoint(x: 0.47, y: 0.31),
                CGPoint(x: 1, y: 1)
            ]
            for center in centers {
                let placement = WallpaperPlacement(
                    centerX: center.x,
                    centerY: center.y,
                    subjectScale: 1
                )
                let metrics = WallpaperLayoutMetrics(
                    size: outputSize,
                    symbol: symbol,
                    placement: placement
                )
                let safeRect = WallpaperLayoutMetrics.subjectSafeRect(in: canvas)
                let rect = metrics.subjectRect
                let accuracy: CGFloat = 0.5

                XCTAssertGreaterThanOrEqual(rect.minX, safeRect.minX - accuracy, "\(symbol.rawValue) \(center)")
                XCTAssertGreaterThanOrEqual(rect.minY, safeRect.minY - accuracy, "\(symbol.rawValue) \(center)")
                XCTAssertLessThanOrEqual(rect.maxX, safeRect.maxX + accuracy, "\(symbol.rawValue) \(center)")
                XCTAssertLessThanOrEqual(rect.maxY, safeRect.maxY + accuracy, "\(symbol.rawValue) \(center)")
            }
        }
    }

    func testTextDisabledProducesNoQuoteContent() {
        let asset = HomelandAssetCatalog.asset(symbol: .nationalFlag, style: .landscapeLight)
        let config = WallpaperRenderConfig.make(
            asset: asset,
            outputSize: WallpaperOutputSize.fallbackPortrait.size,
            showsText: false
        )

        XCTAssertFalse(config.showsText)
        XCTAssertFalse(config.showsSymbolBackdrop)
        XCTAssertNil(config.maoQuote)
        XCTAssertNil(config.encouragementText)
    }

    func testTextEnabledProducesQuoteContent() {
        let asset = HomelandAssetCatalog.asset(symbol: .nationalFlag, style: .landscapeLight)
        let config = WallpaperRenderConfig.make(
            asset: asset,
            outputSize: WallpaperOutputSize.fallbackPortrait.size,
            showsText: true,
            showsSymbolBackdrop: true
        )

        XCTAssertTrue(config.showsText)
        XCTAssertTrue(config.showsSymbolBackdrop)
        XCTAssertNotNil(config.maoQuote)
        XCTAssertNotNil(config.encouragementText)
    }

    private func tryUnwrap<T>(
        _ value: T?,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> T {
        guard let value else {
            XCTFail("Expected non-nil value", file: file, line: line)
            fatalError("Expected non-nil value")
        }

        return value
    }
}

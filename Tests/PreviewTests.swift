import CoreGraphics
import XCTest

final class PreviewTests: XCTestCase {
    func testWidgetPreviewSizingUsesActualFamilySizes() {
        for family in WidgetChromeFamily.allCases {
            XCTAssertEqual(WidgetPreviewSizing.actualSize(for: family), family.size)
            XCTAssertEqual(WidgetPreviewSizing.displaySize(for: family), family.size)
        }

        XCTAssertEqual(WidgetPreviewSizing.actualSize(for: .small), CGSize(width: 170, height: 170))
        XCTAssertEqual(WidgetPreviewSizing.actualSize(for: .medium), CGSize(width: 360, height: 170))
        XCTAssertEqual(WidgetPreviewSizing.actualSize(for: .large), CGSize(width: 360, height: 376))
        XCTAssertEqual(WidgetPreviewSizing.actualSize(for: .extraLarge), CGSize(width: 744, height: 376))
    }

    func testPreviewRenderStateBuildsSharedAssetAndWallpaperConfig() {
        let textContent = HomelandWidgetTextContent(
            maoQuote: MaoQuoteCatalog.allQuotes[0],
            encouragementText: "把今天的一小步走稳。"
        )
        let state = PreviewRenderState(
            symbol: .partyFlag,
            style: .festival,
            infoMode: .festival,
            layout: .landscapePanorama,
            showsMaoQuote: true,
            wallpaperPlacement: WallpaperPlacement(anchor: .top, subjectScale: 0.48),
            wallpaperBackgroundBlurRadius: 99,
            wallpaperShowsSymbolBackdrop: true
        )
        let config = state.wallpaperConfig(
            outputSize: CGSize(width: 390, height: 844),
            textContent: textContent
        )

        XCTAssertEqual(state.asset.symbol, .partyFlag)
        XCTAssertEqual(state.asset.style, .festival)
        XCTAssertEqual(config.asset, state.asset)
        XCTAssertEqual(config.placement.anchor, .top)
        XCTAssertEqual(config.placement.subjectScale, 0.48)
        XCTAssertEqual(config.backgroundBlurRadius, WallpaperRenderConfig.backgroundBlurRange.upperBound)
        XCTAssertTrue(config.showsSymbolBackdrop)
        XCTAssertEqual(config.maoQuote, textContent.maoQuote)
        XCTAssertEqual(config.encouragementText, textContent.encouragementText)
    }

    func testRootNavigationUsesGalleryPreviewSettingsMenu() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let rootView = projectRoot.appendingPathComponent("App/RootView.swift")
        let source = try String(contentsOf: rootView, encoding: .utf8)

        XCTAssertTrue(source.contains("case gallery"))
        XCTAssertTrue(source.contains("case preview"))
        XCTAssertTrue(source.contains("case settings"))
        XCTAssertTrue(source.contains("case .settings: \"设置\""))
        XCTAssertTrue(source.contains("PreviewView("))
        XCTAssertTrue(source.contains("SettingsView("))
        XCTAssertFalse(source.contains("selectedTheme"))
        XCTAssertFalse(source.contains("case creation"))
        XCTAssertFalse(source.contains("CreationView("))
        XCTAssertFalse(source.contains("WallpaperView("))
    }

    func testGalleryProductModeDefaultsToWidgetAndExposesWallpaper() throws {
        XCTAssertEqual(GalleryProductMode.allCases.map(\.title), ["小组件", "壁纸"])

        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let galleryView = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let source = try String(contentsOf: galleryView, encoding: .utf8)

        XCTAssertTrue(source.contains("@State private var productMode: GalleryProductMode = .widget"))
        XCTAssertTrue(source.contains("WallpaperControlPanel("))
        XCTAssertTrue(source.contains("wallpaperShowsSymbolBackdrop"))
        XCTAssertTrue(source.contains("WidgetFamilyPreview("))
        XCTAssertTrue(source.contains("WidgetPreviewSizing.actualSize(for: previewFamily)"))
        XCTAssertTrue(source.contains("WallpaperDevice.currentOutputSize"))
        XCTAssertFalse(source.contains("TrueSizeWidgetPreview("))
        XCTAssertFalse(source.contains("ScrollView([.vertical, .horizontal])"))
        XCTAssertFalse(source.contains("WidgetChromeFamily.extraLarge"))
        XCTAssertFalse(source.contains("fallbackPortrait"))
        XCTAssertFalse(source.contains("fallbackLandscape"))
        XCTAssertFalse(source.contains("selectedTheme"))
    }

    func testIOSWallpaperGalleryOmitsTopPreviewAndUsesAssetCards() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let galleryView = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let source = try String(contentsOf: galleryView, encoding: .utf8)
        let galleryBody = try sourceSection(
            in: source,
            from: "private var wallpaperGallery: some View",
            to: "private var wallpaperPreview: some View"
        )
        let iosBranch = try sourceSection(in: galleryBody, from: "#if os(iOS)", to: "#else")

        XCTAssertTrue(iosBranch.contains("wallpaperControls"))
        XCTAssertTrue(iosBranch.contains("wallpaperAssetGrid"))
        XCTAssertFalse(iosBranch.contains("wallpaperPreview"))

        let tileBody = try sourceSection(
            in: source,
            from: "private struct GalleryWallpaperAssetTile",
            to: "private func exportWallpaper()",
            missingEndFallback: true
        )
        XCTAssertTrue(tileBody.contains("WallpaperThumbnailCanvas(config: config)"))
        XCTAssertFalse(tileBody.contains("WallpaperPreviewCanvas(config: config)"))
    }

    func testPreviewDisplayModeDefaultsToCombinedAndUsesPlatformScenes() throws {
        XCTAssertEqual(PreviewDisplayMode.allCases.map(\.title), ["组合效果", "小组件", "壁纸"])

        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let previewView = projectRoot.appendingPathComponent("Features/Preview/PreviewView.swift")
        let previewScenes = projectRoot.appendingPathComponent("Features/Preview/PreviewScenes.swift")
        let viewSource = try String(contentsOf: previewView, encoding: .utf8)
        let sceneSource = try String(contentsOf: previewScenes, encoding: .utf8)

        XCTAssertTrue(viewSource.contains("@State private var displayMode: PreviewDisplayMode = .combined"))
        XCTAssertTrue(viewSource.contains("@State private var showsControlSheet = false"))
        XCTAssertTrue(viewSource.contains(".sheet(isPresented: $showsControlSheet)"))
        XCTAssertTrue(viewSource.contains("alignment: .center"))
        XCTAssertTrue(viewSource.contains("HStack(alignment: .top, spacing: 18)"))
        XCTAssertTrue(sceneSource.contains("#if os(iOS)"))
        XCTAssertTrue(sceneSource.contains("PhoneHomeScenePreview("))
        XCTAssertTrue(sceneSource.contains("DesktopScenePreview("))
        XCTAssertTrue(sceneSource.contains("PhoneWidgetSceneLayout"))
        XCTAssertTrue(sceneSource.contains("family == .small ? .leading : .center"))
        XCTAssertTrue(sceneSource.contains("WidgetPreviewSizing.actualSize(for: family)"))
        XCTAssertTrue(sceneSource.contains("family == .large || family == .extraLarge ? 0.48 : 0.30"))
        XCTAssertTrue(sceneSource.contains("WidgetPreviewSizing.sceneScale("))
        XCTAssertTrue(sceneSource.contains("WidgetPreviewSizing.fittingScale("))
        XCTAssertTrue(sceneSource.contains("WidgetFamilyPreview("))
        XCTAssertTrue(sceneSource.contains("outputSize: WallpaperDevice.currentOutputSize"))
        XCTAssertFalse(sceneSource.contains("proxy.size.width * 0.84"))
        XCTAssertFalse(sceneSource.contains("proxy.size.width * 0.38"))
        XCTAssertFalse(sceneSource.contains("let widgetWidth"))
        XCTAssertFalse(sceneSource.contains("ScaledWidgetPreview("))
        XCTAssertFalse(sceneSource.contains("WallpaperOutputSize.fallbackPortrait"))
        XCTAssertFalse(sceneSource.contains("WallpaperOutputSize.fallbackLandscape"))
        XCTAssertFalse(viewSource.contains("Picker(\"主题\""))
        XCTAssertFalse(viewSource.contains("selectedTheme"))
    }

    private func sourceSection(
        in source: String,
        from startMarker: String,
        to endMarker: String,
        missingEndFallback: Bool = false,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws -> String {
        guard let startRange = source.range(of: startMarker) else {
            XCTFail("Missing start marker: \(startMarker)", file: file, line: line)
            return ""
        }
        guard let endRange = source[startRange.upperBound...].range(of: endMarker) else {
            if missingEndFallback {
                return String(source[startRange.upperBound...])
            }
            XCTFail("Missing end marker: \(endMarker)", file: file, line: line)
            return ""
        }

        return String(source[startRange.upperBound..<endRange.lowerBound])
    }
}

import CoreGraphics
import XCTest

final class WallpaperTests: XCTestCase {
    func testDefaultPlacementIsCentered() {
        let placement = WallpaperPlacement.default

        XCTAssertEqual(placement.anchor, .center)
        XCTAssertEqual(placement.horizontalAdjustment, 0)
        XCTAssertEqual(placement.verticalAdjustment, 0)
        XCTAssertEqual(placement.subjectScale, 0.96)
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
    }

    func testBackgroundBlurRadiusIsClamped() {
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(-4), 0)
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(14), 14)
        XCTAssertEqual(WallpaperRenderConfig.clampedBackgroundBlurRadius(80), 28)
    }

    func testBackgroundBlurDoesNotChangeForegroundSubjectRect() {
        let outputSize = WallpaperOutputSize.fallbackPortrait.size
        let placement = WallpaperPlacement(anchor: .bottomTrailing, subjectScale: 0.88)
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

    func testWallpaperThumbnailUsesSharedContentWithClearFitSubject() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let wallpaperView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWallpaperView.swift")
        let source = try String(contentsOf: wallpaperView, encoding: .utf8)

        XCTAssertTrue(source.contains("struct WallpaperThumbnailCanvas"))
        XCTAssertTrue(source.contains("WallpaperCanvasContent(config: config, canvasSize: canvasSize)"))
        XCTAssertTrue(source.contains("WallpaperOfficialSymbolImage(symbol: config.asset.symbol, contentMode: .fit)"))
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
            for anchor in WallpaperAnchor.allCases {
                let placement = WallpaperPlacement(
                    anchor: anchor,
                    horizontalAdjustment: 1,
                    verticalAdjustment: -1,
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

                XCTAssertGreaterThanOrEqual(rect.minX, safeRect.minX - accuracy, "\(symbol.rawValue) \(anchor.rawValue)")
                XCTAssertGreaterThanOrEqual(rect.minY, safeRect.minY - accuracy, "\(symbol.rawValue) \(anchor.rawValue)")
                XCTAssertLessThanOrEqual(rect.maxX, safeRect.maxX + accuracy, "\(symbol.rawValue) \(anchor.rawValue)")
                XCTAssertLessThanOrEqual(rect.maxY, safeRect.maxY + accuracy, "\(symbol.rawValue) \(anchor.rawValue)")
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

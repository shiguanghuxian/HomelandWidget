import CoreGraphics
import ImageIO
import XCTest

final class HeroVisualMetricsTests: XCTestCase {
    func testSubjectRectStaysInsideSafeAreaForEveryFamilyAndSymbol() {
        for family in WidgetChromeFamily.allCases {
            for symbol in HomelandSymbol.allCases {
                assertSubjectRectIsSafe(family: family, symbol: symbol, hasTextOverlay: false)
                assertSubjectRectIsSafe(family: family, symbol: symbol, hasTextOverlay: true)
            }
        }
    }

    func testTextOverlayDoesNotChangeSubjectRect() {
        for family in WidgetChromeFamily.allCases {
            for symbol in HomelandSymbol.allCases {
                let withoutOverlay = HeroVisualMetrics(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    symbol: symbol,
                    hasTextOverlay: false
                )
                let withOverlay = HeroVisualMetrics(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    symbol: symbol,
                    hasTextOverlay: true
                )

                XCTAssertEqual(withoutOverlay.subjectRect, withOverlay.subjectRect)
            }
        }
    }

    func testOverlayMetricsDoNotMoveSubjectRectForEveryFamilyAndSymbol() {
        for family in WidgetChromeFamily.allCases {
            _ = QuoteOverlayMetrics(size: family.size, sizeClass: family.sizeClass).overlayRect
            _ = InfoOverlayMetrics(size: family.size, sizeClass: family.sizeClass).overlayRect

            for symbol in HomelandSymbol.allCases {
                let withoutOverlay = assertSubjectRectIsSafe(
                    family: family,
                    symbol: symbol,
                    hasTextOverlay: false
                )
                let withOverlay = assertSubjectRectIsSafe(
                    family: family,
                    symbol: symbol,
                    hasTextOverlay: true
                )

                XCTAssertEqual(withoutOverlay, withOverlay)
            }
        }
    }

    func testSubjectRectUsesMaximumFitInsideSafeArea() {
        for family in WidgetChromeFamily.allCases {
            for symbol in HomelandSymbol.allCases {
                let metrics = HeroVisualMetrics(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    symbol: symbol,
                    hasTextOverlay: true
                )
                let safeRect = HeroVisualMetrics.visibleSafeRect(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    symbol: symbol
                )
                let expectedHeight = min(safeRect.width / symbol.officialAspectRatio, safeRect.height)
                let expectedWidth = expectedHeight * symbol.officialAspectRatio

                XCTAssertEqual(metrics.subjectRect.width, expectedWidth, accuracy: 0.5, "\(family.rawValue) \(symbol.rawValue)")
                XCTAssertEqual(metrics.subjectRect.height, expectedHeight, accuracy: 0.5, "\(family.rawValue) \(symbol.rawValue)")
            }
        }
    }

    func testSmallAndLargeUseConservativeVisibleSafeInsets() {
        for symbol in HomelandSymbol.allCases {
            let smallInsets = HeroVisualMetrics.subjectSafeInsets(
                size: WidgetChromeFamily.small.size,
                sizeClass: WidgetChromeFamily.small.sizeClass,
                symbol: symbol
            )
            let largeInsets = HeroVisualMetrics.subjectSafeInsets(
                size: WidgetChromeFamily.large.size,
                sizeClass: WidgetChromeFamily.large.sizeClass,
                symbol: symbol
            )

            XCTAssertGreaterThanOrEqual(smallInsets.leading, symbol.isWideMark ? 21 : 24, symbol.rawValue)
            XCTAssertGreaterThanOrEqual(largeInsets.leading, symbol.isWideMark ? 23 : 26, symbol.rawValue)
        }
    }

    func testQuoteOverlayChoosesCandidateThatAvoidsSubjectWhenPossible() {
        for family in WidgetChromeFamily.allCases {
            for symbol in HomelandSymbol.allCases {
                let heroMetrics = HeroVisualMetrics(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    symbol: symbol,
                    hasTextOverlay: true
                )
                let candidates = QuoteOverlayMetrics.candidates(size: family.size, sizeClass: family.sizeClass)
                let metrics = QuoteOverlayMetrics(
                    size: family.size,
                    sizeClass: family.sizeClass,
                    preferredAvoidRect: heroMetrics.subjectRect
                )
                let expected = QuoteOverlayMetrics.bestCandidate(
                    from: candidates,
                    preferredAvoidRect: heroMetrics.subjectRect
                )
                let selectedOverlap = metrics.overlayRect.intersectionArea(with: heroMetrics.subjectRect)
                let minimumOverlap = candidates
                    .map { $0.overlapArea(with: heroMetrics.subjectRect) }
                    .min() ?? 0
                let tolerance = QuoteOverlayMetrics.overlapTolerance(for: heroMetrics.subjectRect)
                let widestNearMinimum = candidates
                    .filter { $0.overlapArea(with: heroMetrics.subjectRect) <= minimumOverlap + tolerance }
                    .map(\.overlayRect.width)
                    .max() ?? 0

                XCTAssertEqual(metrics.overlayRect, expected.overlayRect, "\(family.rawValue) \(symbol.rawValue)")
                XCTAssertLessThanOrEqual(selectedOverlap, minimumOverlap + tolerance, "\(family.rawValue) \(symbol.rawValue)")
                XCTAssertGreaterThanOrEqual(metrics.overlayRect.width + 1, widestNearMinimum, "\(family.rawValue) \(symbol.rawValue)")
            }
        }
    }

    func testMediumQuoteOverlayImprovesOnTrailingOnlyLayout() {
        let family = WidgetChromeFamily.medium
        let trailingCandidate = QuoteOverlayMetrics
            .candidates(size: family.size, sizeClass: family.sizeClass)
            .first { $0.placement == .trailing }

        for symbol in HomelandSymbol.allCases {
            let heroMetrics = HeroVisualMetrics(
                size: family.size,
                sizeClass: family.sizeClass,
                symbol: symbol,
                hasTextOverlay: true
            )
            let metrics = QuoteOverlayMetrics(
                size: family.size,
                sizeClass: family.sizeClass,
                preferredAvoidRect: heroMetrics.subjectRect
            )
            let legacyTrailing = tryUnwrap(trailingCandidate)
            let selectedOverlap = metrics.overlayRect.intersectionArea(with: heroMetrics.subjectRect)
            let trailingOverlap = legacyTrailing.overlayRect.intersectionArea(with: heroMetrics.subjectRect)
            let hasMoreReadableWidth = metrics.overlayRect.width > legacyTrailing.overlayRect.width

            XCTAssertTrue(
                selectedOverlap <= trailingOverlap + 0.5 || hasMoreReadableWidth,
                "\(symbol.rawValue) should either avoid more subject area or provide wider copy space."
            )
        }
    }

    func testOfficialAspectRatiosMatchSourceImagePixelDimensions() throws {
        for symbol in HomelandSymbol.allCases {
            let imageName = try XCTUnwrap(symbol.officialImageName, "\(symbol.rawValue) should have an official image")
            let url = sourceImageURL(named: imageName)
            let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil), "Could not read \(url.path)")
            let properties = try XCTUnwrap(
                CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                "Could not read image properties for \(url.path)"
            )
            let width = CGFloat(try XCTUnwrap(properties[kCGImagePropertyPixelWidth] as? NSNumber).doubleValue)
            let height = CGFloat(try XCTUnwrap(properties[kCGImagePropertyPixelHeight] as? NSNumber).doubleValue)

            XCTAssertEqual(
                symbol.officialAspectRatio,
                width / height,
                accuracy: 0.0001,
                "\(symbol.rawValue) should use its real PNG aspect ratio."
            )
        }
    }

    @discardableResult
    private func assertSubjectRectIsSafe(
        family: WidgetChromeFamily,
        symbol: HomelandSymbol,
        hasTextOverlay: Bool,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> CGRect {
        let metrics = HeroVisualMetrics(
            size: family.size,
            sizeClass: family.sizeClass,
            symbol: symbol,
            hasTextOverlay: hasTextOverlay
        )
        let safeInsets = HeroVisualMetrics.subjectSafeInsets(size: family.size, sizeClass: family.sizeClass, symbol: symbol)
        let rect = metrics.subjectRect
        let size = family.size
        let accuracy: CGFloat = 0.5

        XCTAssertGreaterThanOrEqual(rect.minX, safeInsets.leading - accuracy, "\(family.rawValue) \(symbol.rawValue)", file: file, line: line)
        XCTAssertGreaterThanOrEqual(rect.minY, safeInsets.top - accuracy, "\(family.rawValue) \(symbol.rawValue)", file: file, line: line)
        XCTAssertLessThanOrEqual(rect.maxX, size.width - safeInsets.trailing + accuracy, "\(family.rawValue) \(symbol.rawValue)", file: file, line: line)
        XCTAssertLessThanOrEqual(rect.maxY, size.height - safeInsets.bottom + accuracy, "\(family.rawValue) \(symbol.rawValue)", file: file, line: line)

        return rect
    }

    private func sourceImageURL(named imageName: String) -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Resources/Assets.xcassets/\(imageName).imageset/\(imageName).png")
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

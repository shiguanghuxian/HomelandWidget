import XCTest
import ImageIO

#if canImport(WidgetKit)
import WidgetKit
#endif

final class ModelDefaultsTests: XCTestCase {
    func testEnumCoverage() {
        XCTAssertEqual(HomelandSymbol.allCases.count, 7)
        XCTAssertEqual(VisualStyle.allCases.count, 5)
        XCTAssertEqual(ThemeStyle.allCases.count, 5)
        XCTAssertEqual(InfoMode.allCases.count, 3)
        XCTAssertEqual(WidgetLayout.allCases.count, 5)
        XCTAssertTrue(MaoQuoteCatalog.defaultShowsQuote)
    }

    func testAssetCatalogContainsThirtyGeneratedVisualAssets() {
        XCTAssertEqual(HomelandAssetCatalog.allAssets.count, 30)
        XCTAssertTrue(HomelandAssetCatalog.allAssets.allSatisfy { !$0.backgroundImageName.isEmpty })
    }

    func testRedScarfUsesYoungPioneersBackgroundFamily() {
        let asset = HomelandAssetCatalog.asset(symbol: .redScarf, style: .youthClean)
        XCTAssertEqual(asset.backgroundImageName, "hw_youngPioneersFlag_youthClean")
    }

    func testAllSymbolsUseOfficialLayers() {
        let expectedOfficialNames: [HomelandSymbol: String] = [
            .nationalFlag: "official_national_flag",
            .nationalEmblem: "official_national_emblem",
            .partyFlag: "official_party_flag",
            .partyEmblem: "official_party_emblem",
            .youngPioneersFlag: "official_young_pioneers_flag",
            .youngPioneersEmblem: "official_young_pioneers_emblem",
            .redScarf: "official_red_scarf"
        ]

        for symbol in HomelandSymbol.allCases {
            XCTAssertEqual(symbol.officialImageName, expectedOfficialNames[symbol])
            XCTAssertTrue(symbol.requiresUnmodifiedOfficialRendering)

            let asset = HomelandAssetCatalog.asset(symbol: symbol, style: .festival)
            XCTAssertEqual(asset.officialLayerName, expectedOfficialNames[symbol])
        }
    }

    func testOfficialWidgetAssetsAreDownsampled() throws {
        let testFile = URL(fileURLWithPath: #filePath)
        let projectRoot = testFile
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let assetRoot = projectRoot.appendingPathComponent("Resources/Assets.xcassets")

        guard FileManager.default.fileExists(atPath: assetRoot.path) else {
            throw XCTSkip("Source asset catalog is not available in this test environment.")
        }

        for symbol in HomelandSymbol.allCases {
            let assetName = try XCTUnwrap(symbol.officialImageName)
            let imageSet = assetRoot.appendingPathComponent("\(assetName).imageset")
            let contents = try FileManager.default.contentsOfDirectory(
                at: imageSet,
                includingPropertiesForKeys: nil
            )
            let imageURL = try XCTUnwrap(contents.first { ["png", "jpg", "jpeg"].contains($0.pathExtension.lowercased()) })
            let source = try XCTUnwrap(CGImageSourceCreateWithURL(imageURL as CFURL, nil))
            let properties = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
            let width = try XCTUnwrap(properties[kCGImagePropertyPixelWidth] as? Int)
            let height = try XCTUnwrap(properties[kCGImagePropertyPixelHeight] as? Int)

            XCTAssertLessThanOrEqual(max(width, height), 1024, "\(assetName) should be widget-friendly.")
        }
    }

    func testWidgetBackgroundUsesTextureContainer() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let timelineProvider = projectRoot.appendingPathComponent("Widgets/HomelandTimelineProvider.swift")
        let cardView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWidgetCard.swift")

        let timelineSource = try String(contentsOf: timelineProvider, encoding: .utf8)
        let cardSource = try String(contentsOf: cardView, encoding: .utf8)

        XCTAssertTrue(timelineSource.contains("HomelandWidgetTextureBackground"))
        XCTAssertFalse(timelineSource.contains("Color.clear"))
        XCTAssertTrue(cardSource.contains("HeroSymbolBackdropLayer"))
        XCTAssertTrue(cardSource.contains("contentMode: .fill"))
        XCTAssertFalse(cardSource.contains("HomelandSymbolMark(symbol: asset.symbol, contentMode: .fill"))
        XCTAssertTrue(cardSource.contains("HomelandSymbolMark(symbol: asset.symbol, renderStyle: renderStyle)"))
    }

    func testQuoteCopyPrefersSingleLineWithoutDroppingFallbacks() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let cardView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWidgetCard.swift")
        let cardSource = try String(contentsOf: cardView, encoding: .utf8)

        XCTAssertTrue(cardSource.contains("ViewThatFits(in: [.horizontal, .vertical])"))
        XCTAssertTrue(cardSource.contains("quoteLineLimit: 1"))
        XCTAssertTrue(cardSource.contains("encouragementLineLimit: 1"))
        XCTAssertTrue(cardSource.contains("encouragementMinimumScaleFactor"))
        XCTAssertTrue(cardSource.contains("requiredEncouragementQuoteBlock"))
        XCTAssertTrue(cardSource.contains("requiresEncouragement: true"))
        XCTAssertTrue(cardSource.contains("quote.authorAttribution"))
        XCTAssertTrue(cardSource.contains(".widgetAccentable(false)"))
        XCTAssertFalse(cardSource.contains("quote.displaySource"))
    }

#if canImport(WidgetKit)
    func testWidgetRenderStyleMapsWidgetKitModes() {
        XCTAssertEqual(
            HomelandWidgetRenderStyle(widgetRenderingMode: .fullColor, showsContainerBackground: true),
            .fullColor
        )
        XCTAssertEqual(
            HomelandWidgetRenderStyle(widgetRenderingMode: .accented, showsContainerBackground: true),
            .accented
        )
        XCTAssertEqual(
            HomelandWidgetRenderStyle(widgetRenderingMode: .vibrant, showsContainerBackground: true),
            .vibrant
        )
        XCTAssertEqual(
            HomelandWidgetRenderStyle(widgetRenderingMode: .fullColor, showsContainerBackground: false),
            .vibrant
        )
    }
#endif
}

import XCTest
import ImageIO

#if canImport(WidgetKit)
import WidgetKit
#endif

final class ModelDefaultsTests: XCTestCase {
    func testEnumCoverage() {
        XCTAssertEqual(HomelandSymbol.allCases.count, 6)
        XCTAssertFalse(HomelandSymbol.allCases.map(\.rawValue).contains("redScarf"))
        XCTAssertEqual(VisualStyle.allCases.count, 5)
        XCTAssertEqual(InfoMode.allCases.count, 3)
        XCTAssertEqual(WidgetLayout.allCases.count, 5)
        XCTAssertTrue(MaoQuoteCatalog.defaultShowsQuote)
    }

    func testAssetCatalogContainsThirtyGeneratedVisualAssets() {
        XCTAssertEqual(HomelandAssetCatalog.allAssets.count, 30)
        XCTAssertTrue(HomelandAssetCatalog.allAssets.allSatisfy { !$0.backgroundImageName.isEmpty })
    }

    func testDefaultVisibleSymbolIsNationalEmblem() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let rootView = projectRoot.appendingPathComponent("App/RootView.swift")
        let previewState = projectRoot.appendingPathComponent("Shared/Models/PreviewRenderState.swift")
        let widgetIntent = projectRoot.appendingPathComponent("Widgets/HomelandWidgetIntent.swift")

        XCTAssertTrue(try String(contentsOf: rootView, encoding: .utf8).contains("@State private var selectedSymbol: HomelandSymbol = .nationalEmblem"))
        XCTAssertTrue(try String(contentsOf: previewState, encoding: .utf8).contains("symbol: HomelandSymbol = .nationalEmblem"))
        XCTAssertTrue(try String(contentsOf: widgetIntent, encoding: .utf8).contains("@Parameter(title: \"标志\", default: .nationalEmblem)"))
    }

    func testVisibleSymbolOrderPrioritizesNationalEmblem() {
        XCTAssertEqual(HomelandSymbol.displayOrder.first, .nationalEmblem)
        XCTAssertEqual(Set(HomelandSymbol.displayOrder), Set(HomelandSymbol.allCases))
        XCTAssertEqual(HomelandAssetCatalog.visualSymbols.first, .nationalEmblem)
        XCTAssertTrue(
            HomelandAssetCatalog.allAssets
                .prefix(VisualStyle.allCases.count)
                .allSatisfy { $0.symbol == .nationalEmblem }
        )
        XCTAssertEqual(GallerySymbolFilter.allCases.dropFirst().first, .symbol(.nationalEmblem))
    }

    func testBackgroundKindSeparatesFlagsFromEmblems() {
        XCTAssertEqual(HomelandSymbol.nationalFlag.backgroundKind, .flagScenery)
        XCTAssertEqual(HomelandSymbol.partyFlag.backgroundKind, .flagScenery)
        XCTAssertEqual(HomelandSymbol.youngPioneersFlag.backgroundKind, .flagScenery)
        XCTAssertEqual(HomelandSymbol.nationalEmblem.backgroundKind, .emblemLandmark)
        XCTAssertEqual(HomelandSymbol.partyEmblem.backgroundKind, .emblemLandmark)
        XCTAssertEqual(HomelandSymbol.youngPioneersEmblem.backgroundKind, .emblemLandmark)
    }

    func testGallerySymbolFilterCoversEveryVisibleSymbol() {
        XCTAssertEqual(GallerySymbolFilter.allCases.count, HomelandSymbol.allCases.count + 1)
        XCTAssertEqual(HomelandAssetCatalog.allAssets.filter(GallerySymbolFilter.all.matches).count, 30)

        for symbol in HomelandSymbol.allCases {
            let filteredAssets = HomelandAssetCatalog.allAssets.filter(GallerySymbolFilter.symbol(symbol).matches)
            XCTAssertEqual(filteredAssets.count, VisualStyle.allCases.count)
            XCTAssertTrue(filteredAssets.allSatisfy { $0.symbol == symbol })
        }
    }

    func testWidgetRefreshPolicyAndKindAreShared() throws {
        XCTAssertEqual(HomelandWidgetRefreshPolicy.encouragementRefreshInterval, 60 * 60)
        XCTAssertEqual(HomelandWidgetKind.glance, "com.shiguanghuxian.HomelandWidget.glance")

        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let timelineProvider = projectRoot.appendingPathComponent("Widgets/HomelandTimelineProvider.swift")
        let widgetBundle = projectRoot.appendingPathComponent("Widgets/HomelandWidgetBundle.swift")
        let galleryView = projectRoot.appendingPathComponent("Features/Gallery/GalleryView.swift")
        let refreshService = projectRoot.appendingPathComponent("App/WidgetRefreshService.swift")

        XCTAssertTrue(try String(contentsOf: timelineProvider, encoding: .utf8).contains("HomelandWidgetRefreshPolicy.encouragementRefreshInterval"))
        XCTAssertTrue(try String(contentsOf: widgetBundle, encoding: .utf8).contains("HomelandWidgetKind.glance"))
        XCTAssertTrue(try String(contentsOf: galleryView, encoding: .utf8).contains("WidgetRefreshService.reloadGlanceTimelines()"))
        XCTAssertTrue(try String(contentsOf: refreshService, encoding: .utf8).contains("reloadTimelines(ofKind: HomelandWidgetKind.glance)"))
    }

    func testMacAppStorePackagingSettingsAreValid() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let projectYML = projectRoot.appendingPathComponent("project.yml")
        let source = try String(contentsOf: projectYML, encoding: .utf8)

        XCTAssertTrue(source.contains("LSApplicationCategoryType: public.app-category.utilities"))
        XCTAssertTrue(source.contains("PRODUCT_NAME: HomelandWidgetWidgets"))
        XCTAssertTrue(source.contains("EXECUTABLE_NAME: HomelandWidgetWidgets"))
        XCTAssertTrue(source.contains("CFBundleDisplayName: 山河屏小组件"))
        XCTAssertTrue(source.contains("PRODUCT_BUNDLE_IDENTIFIER: cn.zuoxiupeng.HomelandWidget"))
        XCTAssertTrue(source.contains("PRODUCT_BUNDLE_IDENTIFIER: cn.zuoxiupeng.HomelandWidget.widgets"))
        XCTAssertFalse(source.contains("PRODUCT_NAME: 山河屏小组件"))
    }

    func testIOSAppStoreOrientationSettingsAreValid() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let projectYML = projectRoot.appendingPathComponent("project.yml")
        let widgetInfo = projectRoot.appendingPathComponent("Widgets/Resources/Info.plist")
        let source = try String(contentsOf: projectYML, encoding: .utf8)
        let widgetInfoSource = try String(contentsOf: widgetInfo, encoding: .utf8)

        XCTAssertTrue(source.contains("UISupportedInterfaceOrientations:"))
        XCTAssertTrue(source.contains("UIInterfaceOrientationPortrait"))
        XCTAssertTrue(source.contains("UIInterfaceOrientationPortraitUpsideDown"))
        XCTAssertTrue(source.contains("UIInterfaceOrientationLandscapeLeft"))
        XCTAssertTrue(source.contains("UIInterfaceOrientationLandscapeRight"))
        XCTAssertFalse(widgetInfoSource.contains("UISupportedInterfaceOrientations"))
    }

    func testPrivacyPolicyMentionsCustomWallpaperBackgroundHandling() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let privacyPolicy = projectRoot.appendingPathComponent("隐私.md")
        let source = try String(contentsOf: privacyPolicy, encoding: .utf8)

        XCTAssertTrue(source.contains("自选壁纸底图"))
        XCTAssertTrue(source.contains("系统照片选择器读取你明确选中的那一张图片或截图"))
        XCTAssertTrue(source.contains("使用当前桌面壁纸"))
        XCTAssertTrue(source.contains("仅保存在你的设备本地"))
    }

    func testAllSymbolsUseOfficialLayers() {
        let expectedOfficialNames: [HomelandSymbol: String] = [
            .nationalFlag: "official_national_flag",
            .nationalEmblem: "official_national_emblem",
            .partyFlag: "official_party_flag",
            .partyEmblem: "official_party_emblem",
            .youngPioneersFlag: "official_young_pioneers_flag",
            .youngPioneersEmblem: "official_young_pioneers_emblem"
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

        XCTAssertFalse(
            FileManager.default.fileExists(
                atPath: assetRoot.appendingPathComponent("official_red_scarf.imageset").path
            )
        )
    }

    func testGeneratedBackgroundResourcesExistForEveryVisibleAsset() throws {
        let testFile = URL(fileURLWithPath: #filePath)
        let projectRoot = testFile
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let assetRoot = projectRoot.appendingPathComponent("Resources/Assets.xcassets")

        guard FileManager.default.fileExists(atPath: assetRoot.path) else {
            throw XCTSkip("Source asset catalog is not available in this test environment.")
        }

        for asset in HomelandAssetCatalog.allAssets {
            let imageSet = assetRoot.appendingPathComponent("\(asset.backgroundImageName).imageset")
            XCTAssertTrue(FileManager.default.fileExists(atPath: imageSet.path), "\(asset.backgroundImageName) should exist")
            let contents = try FileManager.default.contentsOfDirectory(
                at: imageSet,
                includingPropertiesForKeys: nil
            )
            let imageURL = try XCTUnwrap(contents.first { ["png", "jpg", "jpeg"].contains($0.pathExtension.lowercased()) })
            let source = try XCTUnwrap(CGImageSourceCreateWithURL(imageURL as CFURL, nil))
            let properties = try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
            let width = try XCTUnwrap(properties[kCGImagePropertyPixelWidth] as? Int)
            let height = try XCTUnwrap(properties[kCGImagePropertyPixelHeight] as? Int)

            XCTAssertEqual(width, 900, "\(asset.backgroundImageName) should be generated at widget background width.")
            XCTAssertEqual(height, 600, "\(asset.backgroundImageName) should be generated at widget background height.")
        }
    }

    func testWidgetBackgroundUsesTextureContainer() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let timelineProvider = projectRoot.appendingPathComponent("Widgets/HomelandTimelineProvider.swift")
        let cardView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWidgetCard.swift")
        let backgroundView = projectRoot.appendingPathComponent("Shared/Rendering/HomelandWidgetTextureBackground.swift")

        let timelineSource = try String(contentsOf: timelineProvider, encoding: .utf8)
        let cardSource = try String(contentsOf: cardView, encoding: .utf8)
        let backgroundSource = try String(contentsOf: backgroundView, encoding: .utf8)

        XCTAssertTrue(timelineSource.contains("HomelandWidgetTextureBackground"))
        XCTAssertFalse(timelineSource.contains("Color.clear"))
        XCTAssertFalse(cardSource.contains("HeroSymbolBackdropLayer"))
        XCTAssertFalse(cardSource.contains("HeroSymbolBackdropStyle"))
        XCTAssertFalse(cardSource.contains("HomelandSymbolMark(symbol: asset.symbol, contentMode: .fill"))
        XCTAssertFalse(cardSource.contains("LinearGradient("))
        XCTAssertFalse(cardSource.contains(".fill(Color.black.opacity"))
        XCTAssertFalse(backgroundSource.contains("LinearGradient("))
        XCTAssertFalse(backgroundSource.contains("RadialGradient("))
        XCTAssertTrue(cardSource.contains("HomelandSymbolMark(symbol: asset.symbol, renderStyle: renderStyle)"))
        XCTAssertFalse(backgroundSource.contains("HomelandTextureLines"))
        XCTAssertFalse(backgroundSource.contains(".stroke(lineColor"))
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

    func testAssetGenerationScriptUsesSceneryAndLandmarkScenes() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let script = projectRoot.appendingPathComponent("scripts/generate_assets.swift")
        let source = try String(contentsOf: script, encoding: .utf8)

        XCTAssertTrue(source.contains("Resources/Scenic"))
        XCTAssertTrue(source.contains("taishan_sunrise"))
        XCTAssertTrue(source.contains("huangshan_clouds"))
        XCTAssertTrue(source.contains("guilin_river"))
        XCTAssertTrue(source.contains("yangtze_gorge"))
        XCTAssertTrue(source.contains("snow_mountain_lake"))
        XCTAssertTrue(source.contains("zhangjiajie_forest"))
        XCTAssertTrue(source.contains("mount_emei"))
        XCTAssertTrue(source.contains("mount_hua"))
        XCTAssertTrue(source.contains("wuyi_mist"))
        XCTAssertTrue(source.contains("west_lake"))
        XCTAssertTrue(source.contains("tiananmen"))
        XCTAssertTrue(source.contains("temple_of_heaven"))
        XCTAssertTrue(source.contains("forbidden_city_roof"))
        XCTAssertTrue(source.contains("great_wall"))
        XCTAssertTrue(source.contains("summer_palace_bridge"))
        XCTAssertTrue(source.contains("potala_palace"))
        XCTAssertTrue(source.contains("leshan_buddha"))
        XCTAssertTrue(source.contains("mogao_caves"))
        XCTAssertTrue(source.contains("terracotta_army"))
        XCTAssertTrue(source.contains("chengde_resort"))
        XCTAssertFalse(source.contains("official_red_scarf"))
        XCTAssertFalse(source.contains("red_scarf"))
    }

    func testScenicSourceManifestUsesDistributableLicenses() throws {
        let projectRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let manifest = projectRoot.appendingPathComponent("Resources/Scenic/SOURCES.md")
        let source = try String(contentsOf: manifest, encoding: .utf8)
        let expectedScenes = [
            "taishan_sunrise",
            "huangshan_clouds",
            "guilin_river",
            "yangtze_gorge",
            "snow_mountain_lake",
            "zhangjiajie_forest",
            "mount_emei",
            "mount_hua",
            "wuyi_mist",
            "west_lake",
            "tiananmen",
            "temple_of_heaven",
            "forbidden_city_roof",
            "great_wall",
            "summer_palace_bridge",
            "potala_palace",
            "leshan_buddha",
            "mogao_caves",
            "terracotta_army",
            "chengde_resort"
        ]

        for scene in expectedScenes {
            XCTAssertTrue(source.contains("`\(scene).jpg`"), "\(scene) should be documented")
        }

        XCTAssertTrue(source.contains("CC0"))
        XCTAssertTrue(source.contains("CC BY"))
        XCTAssertFalse(source.contains("CC BY-SA"))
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

import CoreGraphics
import Foundation

struct WallpaperRenderConfig: Sendable {
    static let defaultBackgroundBlurRadius: CGFloat = 0
    static let backgroundBlurRange: ClosedRange<CGFloat> = 0...28

    let asset: HomelandAsset
    var placement: WallpaperPlacement
    var outputSize: CGSize
    var maoQuote: MaoQuote?
    var encouragementText: String?
    var backgroundBlurRadius: CGFloat
    var showsSymbolBackdrop: Bool

    init(
        asset: HomelandAsset,
        placement: WallpaperPlacement = .default,
        outputSize: CGSize = WallpaperOutputSize.fallbackPortrait.size,
        maoQuote: MaoQuote? = nil,
        encouragementText: String? = nil,
        backgroundBlurRadius: CGFloat = Self.defaultBackgroundBlurRadius,
        showsSymbolBackdrop: Bool = false
    ) {
        self.asset = asset
        self.placement = placement
        self.outputSize = WallpaperOutputSize(size: outputSize, orientation: .automatic).size
        self.maoQuote = maoQuote
        self.encouragementText = encouragementText
        self.backgroundBlurRadius = Self.clampedBackgroundBlurRadius(backgroundBlurRadius)
        self.showsSymbolBackdrop = showsSymbolBackdrop
    }

    static func make(
        asset: HomelandAsset,
        placement: WallpaperPlacement = .default,
        outputSize: CGSize = WallpaperOutputSize.fallbackPortrait.size,
        date: Date = .now,
        showsText: Bool,
        showsSymbolBackdrop: Bool = false
    ) -> WallpaperRenderConfig {
        let textContent = HomelandWidgetTextContent.make(date: date, showsMaoQuote: showsText)
        return WallpaperRenderConfig(
            asset: asset,
            placement: placement,
            outputSize: outputSize,
            maoQuote: textContent.maoQuote,
            encouragementText: textContent.encouragementText,
            showsSymbolBackdrop: showsSymbolBackdrop
        )
    }

    var showsText: Bool {
        maoQuote != nil
    }

    static func clampedBackgroundBlurRadius(_ value: CGFloat) -> CGFloat {
        min(backgroundBlurRange.upperBound, max(backgroundBlurRange.lowerBound, value))
    }
}

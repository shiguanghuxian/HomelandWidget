import CoreGraphics
import Foundation

struct WallpaperRenderConfig: Sendable {
    static let defaultBackgroundBlurRadius: CGFloat = 0
    static let defaultTextScale: CGFloat = 1
    static let backgroundBlurRange: ClosedRange<CGFloat> = 0...28
    static let textScaleRange: ClosedRange<CGFloat> = 0.70...1.30

    let asset: HomelandAsset
    var backgroundSource: WallpaperBackgroundSource
    var placement: WallpaperPlacement
    var textPlacement: WallpaperTextPlacement
    var textScale: CGFloat
    var outputSize: CGSize
    var maoQuote: MaoQuote?
    var encouragementText: String?
    var backgroundBlurRadius: CGFloat
    var showsSymbolBackdrop: Bool

    init(
        asset: HomelandAsset,
        backgroundSource: WallpaperBackgroundSource = .builtInAsset,
        placement: WallpaperPlacement = .default,
        textPlacement: WallpaperTextPlacement = .default,
        textScale: CGFloat = Self.defaultTextScale,
        outputSize: CGSize = WallpaperOutputSize.fallbackPortrait.size,
        maoQuote: MaoQuote? = nil,
        encouragementText: String? = nil,
        backgroundBlurRadius: CGFloat = Self.defaultBackgroundBlurRadius,
        showsSymbolBackdrop: Bool = false
    ) {
        self.asset = asset
        self.backgroundSource = backgroundSource
        self.placement = placement
        self.textPlacement = textPlacement
        self.textScale = Self.clampedTextScale(textScale)
        self.outputSize = WallpaperOutputSize(size: outputSize, orientation: .automatic).size
        self.maoQuote = maoQuote
        self.encouragementText = encouragementText
        self.backgroundBlurRadius = Self.clampedBackgroundBlurRadius(backgroundBlurRadius)
        self.showsSymbolBackdrop = showsSymbolBackdrop
    }

    static func make(
        asset: HomelandAsset,
        backgroundSource: WallpaperBackgroundSource = .builtInAsset,
        placement: WallpaperPlacement = .default,
        textPlacement: WallpaperTextPlacement = .default,
        textScale: CGFloat = Self.defaultTextScale,
        outputSize: CGSize = WallpaperOutputSize.fallbackPortrait.size,
        date: Date = .now,
        showsText: Bool,
        showsSymbolBackdrop: Bool = false
    ) -> WallpaperRenderConfig {
        let textContent = HomelandWidgetTextContent.make(date: date, showsMaoQuote: showsText)
        return WallpaperRenderConfig(
            asset: asset,
            backgroundSource: backgroundSource,
            placement: placement,
            textPlacement: textPlacement,
            textScale: textScale,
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

    static func clampedTextScale(_ value: CGFloat) -> CGFloat {
        min(textScaleRange.upperBound, max(textScaleRange.lowerBound, value))
    }
}

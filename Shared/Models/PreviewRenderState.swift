import CoreGraphics
import Foundation

struct PreviewRenderState: Hashable {
    var symbol: HomelandSymbol
    var style: VisualStyle
    var infoMode: InfoMode
    var layout: WidgetLayout
    var showsMaoQuote: Bool
    var wallpaperPlacement: WallpaperPlacement
    var wallpaperBackgroundBlurRadius: CGFloat
    var wallpaperShowsSymbolBackdrop: Bool

    init(
        symbol: HomelandSymbol = .nationalEmblem,
        style: VisualStyle = .landscapeLight,
        infoMode: InfoMode = .festival,
        layout: WidgetLayout = .emblemCard,
        showsMaoQuote: Bool = MaoQuoteCatalog.defaultShowsQuote,
        wallpaperPlacement: WallpaperPlacement = .default,
        wallpaperBackgroundBlurRadius: CGFloat = WallpaperRenderConfig.defaultBackgroundBlurRadius,
        wallpaperShowsSymbolBackdrop: Bool = false
    ) {
        self.symbol = symbol
        self.style = style
        self.infoMode = infoMode
        self.layout = layout
        self.showsMaoQuote = showsMaoQuote
        self.wallpaperPlacement = wallpaperPlacement
        self.wallpaperBackgroundBlurRadius = WallpaperRenderConfig.clampedBackgroundBlurRadius(
            wallpaperBackgroundBlurRadius
        )
        self.wallpaperShowsSymbolBackdrop = wallpaperShowsSymbolBackdrop
    }

    var asset: HomelandAsset {
        HomelandAssetCatalog.asset(symbol: symbol, style: style)
    }

    func textContent(date: Date) -> HomelandWidgetTextContent {
        HomelandWidgetTextContent.make(date: date, showsMaoQuote: showsMaoQuote)
    }

    func wallpaperConfig(outputSize: CGSize, date: Date) -> WallpaperRenderConfig {
        wallpaperConfig(outputSize: outputSize, textContent: textContent(date: date))
    }

    func wallpaperConfig(outputSize: CGSize, textContent: HomelandWidgetTextContent) -> WallpaperRenderConfig {
        WallpaperRenderConfig(
            asset: asset,
            placement: wallpaperPlacement,
            outputSize: outputSize,
            maoQuote: showsMaoQuote ? textContent.maoQuote : nil,
            encouragementText: showsMaoQuote ? textContent.encouragementText : nil,
            backgroundBlurRadius: wallpaperBackgroundBlurRadius,
            showsSymbolBackdrop: wallpaperShowsSymbolBackdrop
        )
    }
}

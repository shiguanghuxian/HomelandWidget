import SwiftUI

struct HomelandWallpaperView: View {
    let config: WallpaperRenderConfig

    var body: some View {
        WallpaperCanvasContent(config: config, canvasSize: config.outputSize)
        .frame(width: config.outputSize.width, height: config.outputSize.height)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        [
            config.asset.accessibilityLabel,
            config.maoQuote?.text,
            config.encouragementText
        ].compactMap { $0 }.joined(separator: "，")
    }
}

struct WallpaperThumbnailCanvas: View {
    let config: WallpaperRenderConfig

    var body: some View {
        GeometryReader { proxy in
            let canvasSize = thumbnailCanvasSize(in: proxy.size)

            WallpaperCanvasContent(config: config, canvasSize: canvasSize)
                .frame(width: canvasSize.width, height: canvasSize.height)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(config.outputSize.width / config.outputSize.height, contentMode: .fit)
    }

    private func thumbnailCanvasSize(in containerSize: CGSize) -> CGSize {
        let outputAspectRatio = config.outputSize.width / config.outputSize.height
        let containerAspectRatio = containerSize.width / max(containerSize.height, 1)

        if containerAspectRatio > outputAspectRatio {
            return CGSize(width: containerSize.height * outputAspectRatio, height: containerSize.height)
        }

        return CGSize(width: containerSize.width, height: containerSize.width / outputAspectRatio)
    }
}

private struct WallpaperCanvasContent: View {
    let config: WallpaperRenderConfig
    let canvasSize: CGSize

    var body: some View {
        let metrics = WallpaperLayoutMetrics(
            size: canvasSize,
            symbol: config.asset.symbol,
            placement: config.placement
        )

        ZStack {
            WallpaperBackgroundVisual(config: config)

            WallpaperOfficialSymbolImage(symbol: config.asset.symbol, contentMode: .fit)
                .frame(width: metrics.subjectRect.width, height: metrics.subjectRect.height)
                .position(x: metrics.subjectRect.midX, y: metrics.subjectRect.midY)
                .shadow(color: .black.opacity(0.30), radius: metrics.shadowRadius, y: metrics.shadowOffset)
                .accessibilityHidden(true)
                .zIndex(1)

            if config.showsText {
                WallpaperTextOverlay(config: config, canvasSize: canvasSize)
                    .frame(width: metrics.textRect.width, height: metrics.textRect.height)
                    .position(x: metrics.textRect.midX, y: metrics.textRect.midY)
                    .zIndex(2)
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipped()
    }
}

private struct WallpaperBackgroundVisual: View {
    let config: WallpaperRenderConfig

    var body: some View {
        ZStack {
            HomelandWidgetTextureBackground(asset: config.asset, renderStyle: .fullColor)
                .scaleEffect(backgroundScale)
                .blur(radius: config.backgroundBlurRadius)

            if config.showsSymbolBackdrop {
                WallpaperSymbolBackdropLayer(symbol: config.asset.symbol)
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var backgroundScale: CGFloat {
        config.backgroundBlurRadius > 0 ? 1 + min(config.backgroundBlurRadius / 700, 0.045) : 1
    }
}

struct WallpaperLayoutMetrics {
    let subjectRect: CGRect
    let textRect: CGRect
    let shadowRadius: CGFloat
    let shadowOffset: CGFloat

    init(size: CGSize, symbol: HomelandSymbol, placement: WallpaperPlacement) {
        let canvas = CGRect(origin: .zero, size: size)
        let safeRect = Self.subjectSafeRect(in: canvas)
        let subjectSize = Self.subjectSize(in: safeRect, symbol: symbol, placement: placement)
        let center = Self.subjectCenter(in: safeRect, subjectSize: subjectSize, placement: placement)

        subjectRect = CGRect(
            x: center.x - subjectSize.width / 2,
            y: center.y - subjectSize.height / 2,
            width: subjectSize.width,
            height: subjectSize.height
        )

        let textWidth = min(size.width * 0.86, 980)
        let textHeight = min(max(size.height * 0.105, 150), 260)
        let textBottomInset = max(size.height * 0.075, 92)
        textRect = CGRect(
            x: (size.width - textWidth) / 2,
            y: size.height - textBottomInset - textHeight,
            width: textWidth,
            height: textHeight
        )

        shadowRadius = max(18, min(size.width * 0.035, 48))
        shadowOffset = max(8, min(size.height * 0.010, 24))
    }

    static func subjectSafeRect(in canvas: CGRect) -> CGRect {
        let isLandscape = canvas.width > canvas.height
        let horizontalInset = isLandscape ? max(canvas.width * 0.055, 48) : max(canvas.width * 0.045, 28)
        let topInset = isLandscape ? max(canvas.height * 0.08, 64) : max(canvas.height * 0.08, 76)
        let bottomInset = isLandscape ? max(canvas.height * 0.10, 76) : max(canvas.height * 0.10, 96)
        return canvas.insetBy(dx: horizontalInset, dy: 0)
            .insetBy(top: topInset, left: 0, bottom: bottomInset, right: 0)
    }

    private static func subjectSize(
        in safeRect: CGRect,
        symbol: HomelandSymbol,
        placement: WallpaperPlacement
    ) -> CGSize {
        let aspectRatio = symbol.officialAspectRatio
        let subjectHeight = min(safeRect.width / aspectRatio, safeRect.height) * placement.subjectScale
        return CGSize(width: subjectHeight * aspectRatio, height: subjectHeight)
    }

    private static func subjectCenter(
        in safeRect: CGRect,
        subjectSize: CGSize,
        placement: WallpaperPlacement
    ) -> CGPoint {
        let anchorPoint = placement.anchor.normalizedPoint
        let adjustmentRange = CGSize(width: safeRect.width * 0.18, height: safeRect.height * 0.14)
        let proposed = CGPoint(
            x: safeRect.minX + safeRect.width * anchorPoint.x + placement.horizontalAdjustment * adjustmentRange.width,
            y: safeRect.minY + safeRect.height * anchorPoint.y + placement.verticalAdjustment * adjustmentRange.height
        )
        let halfWidth = subjectSize.width / 2
        let halfHeight = subjectSize.height / 2

        return CGPoint(
            x: min(max(proposed.x, safeRect.minX + halfWidth), safeRect.maxX - halfWidth),
            y: min(max(proposed.y, safeRect.minY + halfHeight), safeRect.maxY - halfHeight)
        )
    }
}

private enum WallpaperSymbolContentMode: Equatable {
    case fit
    case fill
}

private struct WallpaperOfficialSymbolImage: View {
    let symbol: HomelandSymbol
    let contentMode: WallpaperSymbolContentMode

    var body: some View {
        if let imageName = symbol.officialImageName {
            Image(imageName)
                .renderingMode(.original)
                .resizable()
                .aspectRatio(symbol.officialAspectRatio, contentMode: contentMode == .fit ? .fit : .fill)
        }
    }
}

private struct WallpaperSymbolBackdropLayer: View {
    let symbol: HomelandSymbol

    var body: some View {
        GeometryReader { proxy in
            WallpaperOfficialSymbolImage(symbol: symbol, contentMode: .fill)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .scaleEffect(backdropScale)
                .blur(radius: blurRadius)
                .opacity(opacity)
                .clipped()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var backdropScale: CGFloat {
        symbol.backgroundKind == .emblemLandmark ? 1.18 : 1.10
    }

    private var blurRadius: CGFloat {
        symbol.backgroundKind == .emblemLandmark ? 28 : 22
    }

    private var opacity: Double {
        symbol.backgroundKind == .emblemLandmark ? 0.24 : 0.28
    }
}

private struct WallpaperTextOverlay: View {
    let config: WallpaperRenderConfig
    let canvasSize: CGSize

    var body: some View {
        VStack(spacing: 10) {
            if let quote = config.maoQuote {
                Text(quote.text)
                    .font(.system(size: quoteFontSize, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.97))
                    .lineLimit(2)
                    .minimumScaleFactor(0.62)
                    .allowsTightening(true)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let encouragementText = config.encouragementText {
                Text(encouragementText)
                    .font(.system(size: encouragementFontSize, weight: .medium))
                    .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.34).opacity(0.96))
                    .lineLimit(1)
                    .minimumScaleFactor(0.58)
                    .allowsTightening(true)
            }
        }
        .padding(.horizontal, max(canvasSize.width * 0.034, 6))
        .padding(.vertical, max(canvasSize.height * 0.014, 5))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .shadow(color: .black.opacity(0.54), radius: 5, y: 2)
    }

    private var quoteFontSize: CGFloat {
        min(max(canvasSize.width * 0.034, 9), 48)
    }

    private var encouragementFontSize: CGFloat {
        min(max(canvasSize.width * 0.030, 8), 42)
    }
}

private extension CGRect {
    func insetBy(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) -> CGRect {
        CGRect(
            x: minX + left,
            y: minY + top,
            width: max(0, width - left - right),
            height: max(0, height - top - bottom)
        )
    }
}
